# Excalidraw diagram guide (for the Learn agent)

Load this guide only when a diagram would genuinely help.

## When to draw

Draw when a visual simplifies a flow, structure, comparison, state machine, timeline, or spatial relationship. Do not diagram everything: use prose when prose is enough. At most 1–2 diagrams per answer.

## Scene format

Author an Excalidraw scene as JSON. Excalidraw fills in defaults for omitted fields, so keep only what matters. Minimal scene (two boxes joined by an arrow):

```json
{
  "type": "excalidraw",
  "version": 2,
  "source": "opencode-learn",
  "elements": [
    { "id": "a", "type": "rectangle", "x": 40, "y": 40, "width": 160, "height": 80,
      "strokeColor": "#1e1e1e", "backgroundColor": "#a5d8ff", "fillStyle": "solid",
      "strokeWidth": 2, "strokeStyle": "solid", "roughness": 1, "opacity": 100,
      "roundness": { "type": 3 } },
    { "id": "at", "type": "text", "x": 70, "y": 65, "width": 100, "height": 25,
      "text": "Start", "fontSize": 20, "fontFamily": 1, "textAlign": "center",
      "verticalAlign": "middle", "strokeColor": "#1e1e1e", "opacity": 100 },
    { "id": "arr", "type": "arrow", "x": 210, "y": 80, "width": 100, "height": 0,
      "points": [[0, 0], [100, 0]], "startArrowhead": null, "endArrowhead": "arrow",
      "strokeColor": "#1e1e1e", "strokeWidth": 2, "strokeStyle": "solid",
      "roughness": 1, "opacity": 100 }
  ],
  "appState": { "viewBackgroundColor": "#ffffff" },
  "files": {}
}
```

Key fields: shapes (`rectangle`, `ellipse`, `diamond`) need `id,type,x,y,width,height,strokeColor,backgroundColor,fillStyle,strokeWidth,strokeStyle,roughness,opacity` (add `roundness: { "type": 3 }` for rounded corners); text elements add `text,fontSize,fontFamily,textAlign,verticalAlign`; arrows add `points` (coordinates relative to the arrow's `x,y`), `startArrowhead`, `endArrowhead`. Use distinct `backgroundColor`s to group related items, and lay elements out left-to-right or top-to-bottom with enough spacing.

## Steps

1. Write the scene to `~/.config/opencode/excalidraw/out/<topic>.excalidraw`. Reuse the same `<topic>` name to overwrite earlier versions instead of creating new files each time.

2. Render it to PNG by running the render script as a single command (no `cd`, no `&&` chaining):

   `node ~/.config/opencode/excalidraw/render.mjs ~/.config/opencode/excalidraw/out/<topic>.excalidraw ~/.config/opencode/excalidraw/out/<topic>.png`

   Default output is PNG at 2x scale (pass `--scale N` for a different scale). If the user asks for a scalable/vector image, use a `.svg` output path instead — the renderer picks the format from the extension.

3. Embed the image in your response using the absolute path (expand `~` to the real home directory): `![<topic>](<home>/.config/opencode/excalidraw/out/<topic>.png)`, and also mention the file path in plain text so the learner can open it if their client does not render local images. Include a one-line text description of what the diagram shows (it doubles as a fallback and as alt text).

4. Mention that the `.excalidraw` file can be opened and edited at excalidraw.com (Open → file).

If the render fails, check the scene JSON for errors and retry once. Do not block the explanation on a diagram — if it fails twice, describe the diagram in words instead.
