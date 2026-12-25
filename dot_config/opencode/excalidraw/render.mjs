#!/usr/bin/env node
/**
 * render.mjs — Render an Excalidraw scene to PNG or SVG, headlessly.
 *
 * Usage:
 *   node render.mjs <scene.excalidraw|scene.json> <output.png|output.svg> [--scale N] [--background COLOR]
 *
 * - Input:  an Excalidraw scene file ({"type":"excalidraw","elements":[...],...})
 *           or a bare JSON array of elements.
 * - Output: PNG (default) or SVG, chosen by the output file extension.
 * - --scale N       export scale factor (default 2; PNG only)
 * - --background C  override view background color (e.g. #ffffff or transparent)
 *
 * Rendering runs in headless Chromium (playwright-core) and uses the official
 * @excalidraw/excalidraw export API loaded from esm.sh.
 */

import { chromium } from "playwright-core";
import { readFileSync, writeFileSync, mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, extname, resolve } from "node:path";

const EXCALIDRAW_CDN = "https://esm.sh/@excalidraw/excalidraw@0.18.1";

function parseArgs(argv) {
  const args = { scale: 2 };
  const positional = [];
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === "--scale") args.scale = Number(argv[++i]);
    else if (a === "--background") args.background = argv[++i];
    else positional.push(a);
  }
  args.input = positional[0];
  args.output = positional[1];
  return args;
}

function loadScene(path) {
  const raw = JSON.parse(readFileSync(resolve(path), "utf8"));
  // Accept a full scene object or a bare elements array.
  if (Array.isArray(raw)) return { elements: raw, appState: {}, files: {} };
  return {
    elements: raw.elements ?? [],
    appState: raw.appState ?? {},
    files: raw.files ?? {},
  };
}

function buildHtml(scene, mode) {
  const exportFn = mode === "svg" ? "exportToSvg" : "exportToBlob";
  return `<!DOCTYPE html><html><head><meta charset="utf-8"></head>
<body><script type="module">
import { ${exportFn} } from "${EXCALIDRAW_CDN}";
window.__scene = ${JSON.stringify(scene)};
window.__export = async (opts) => {
  const { elements, appState, files } = window.__scene;
  const base = {
    elements,
    appState: {
      ...appState,
      exportBackground: opts.background !== "transparent",
      viewBackgroundColor: opts.background === "transparent" ? "#ffffff" : (opts.background || appState.viewBackgroundColor || "#ffffff"),
      ${mode === "png" ? "exportScale: opts.scale," : ""}
    },
    files: files || {},
    ${mode === "png" ? 'mimeType: "image/png",' : ""}
  };
  const result = await ${exportFn}(base);
  if (typeof result === "string") return { kind: "text", data: result };
  ${mode === "svg" ? 'return { kind: "text", data: new XMLSerializer().serializeToString(result) };' : ""}
  const buf = await result.arrayBuffer();
  let bin = ""; const bytes = new Uint8Array(buf);
  const chunk = 0x8000;
  for (let i = 0; i < bytes.length; i += chunk) bin += String.fromCharCode.apply(null, bytes.subarray(i, i + chunk));
  return { kind: "b64", data: btoa(bin) };
};
window.__ready = true;
</script></body></html>`;
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  if (!args.input || !args.output) {
    console.error("Usage: node render.mjs <scene.excalidraw|json> <output.png|output.svg> [--scale N] [--background COLOR]");
    process.exit(2);
  }
  const scene = loadScene(args.input);
  if (!scene.elements.length) {
    console.error("Scene has no elements.");
    process.exit(1);
  }
  const mode = extname(args.output).toLowerCase() === ".svg" ? "svg" : "png";

  const dir = mkdtempSync(join(tmpdir(), "excalidraw-render-"));
  const pagePath = join(dir, "page.html");
  writeFileSync(pagePath, buildHtml(scene, mode));

  const browser = await chromium.launch({ headless: true });
  try {
    const page = await browser.newPage();
    page.on("pageerror", (e) => console.error("[pageerror]", String(e).slice(0, 400)));
    await page.goto("file://" + pagePath);
    await page.waitForFunction("window.__ready === true", null, { timeout: 90000 });
    const result = await page.evaluate((opts) => window.__export(opts), {
      scale: args.scale,
      background: args.background,
    });
    const outPath = resolve(args.output);
    if (result.kind === "text") {
      writeFileSync(outPath, result.data, "utf8");
    } else {
      writeFileSync(outPath, Buffer.from(result.data, "base64"));
    }
    console.log("WROTE", outPath, mode.toUpperCase());
  } finally {
    await browser.close();
  }
}

main().catch((e) => {
  console.error("RENDER_FAILED:", e.message.split("\n")[0]);
  process.exit(1);
});