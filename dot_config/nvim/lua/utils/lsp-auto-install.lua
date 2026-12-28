local registry_cache
local registry_ready = false
local registry_loading = false
local queue = {}
local queued = {}
local package_cache = {}
local installed_cache = {}
local angular_cache = {}

local function get_registry()
	if registry_cache then
		return registry_cache
	end

	local ok, registry = pcall(require, "mason-registry")

	if not ok then
		vim.notify("mason-registry not available", vim.log.levels.WARN)
		return nil
	end

	registry_cache = registry
	return registry
end

local function ensure_installed(registry, tool_name)
	tool_name = tool_name:match("^%s*(.-)%s*$")

	if installed_cache[tool_name] then
		return
	end

	local pkg = package_cache[tool_name]
	if not pkg then
		local ok, found = pcall(registry.get_package, tool_name)
		if not ok or not found then
			vim.notify("Mason: unknown tool '" .. tool_name .. "'", vim.log.levels.WARN)
			return
		end
		pkg = found
		package_cache[tool_name] = pkg
	end

	if pkg:is_installed() then
		installed_cache[tool_name] = true
		return
	end

	if pkg:is_installing() then
		return
	end

	if not require("utils.toolchain").can_install(tool_name, pkg) then
		return
	end
	vim.notify("Mason: installing " .. tool_name .. "...", vim.log.levels.INFO)
	pkg:install()
end

local function process_queue(registry)
	local pending = queue
	queue = {}
	queued = {}
	for _, tool in ipairs(pending) do
		ensure_installed(registry, tool)
	end
end

local function install_tools(tools)
	local registry = get_registry()

	if not registry then
		return
	end

	-- Deduplicate and skip tools already verified installed this session
	local seen = {}
	for _, tool in ipairs(tools) do
		tool = tool:match("^%s*(.-)%s*$")
		if not seen[tool] and not installed_cache[tool] and not queued[tool] then
			seen[tool] = true
			queued[tool] = true
			table.insert(queue, tool)
		end
	end

	if #queue == 0 then
		return
	end

	if registry_ready then
		process_queue(registry)
		return
	end

	if registry_loading then
		return
	end
	registry_loading = true

	local all_packages = registry.get_all_package_names()

	if #all_packages == 0 then
		-- Registry is empty — needs to fetch from GitHub first
		vim.notify("Mason: registry empty, updating...", vim.log.levels.INFO)

		-- update() downloads the registry index from GitHub
		registry.update(function(success, err_msg)
			registry_loading = false
			if success then
				registry_ready = true
				process_queue(registry)
			else
				queue, queued = {}, {}
				vim.notify(
					"Mason: registry update failed: " .. tostring(err_msg) .. " — run :MasonUpdate manually",
					vim.log.levels.ERROR
				)
			end
		end)
	else
		-- Registry has packages, just refresh local cache (once per session)
		registry.refresh(function()
			registry_loading = false
			registry_ready = true
			process_queue(registry)
		end)
	end
end

-- ============================================================
-- SHARED TOOL GROUPS (avoids repetition)
-- ============================================================
local groups = {
	-- JS/TS base (shared across js/ts/jsx/tsx)
	js_base = {
		"vtsls",
		"prettierd",
		"eslint-lsp",
		"eslint_d", -- linter daemon used by nvim-lint (separate from eslint-lsp)
		"js-debug-adapter",
	},
	-- JSX/TSX extras (React)
	jsx_extras = {
		"rustywind",
		"html-lsp",
		"emmet-language-server",
		"tailwindcss-language-server",
	},
	-- HTML base
	html_base = {
		"html-lsp",
		"emmet-language-server",
		"prettierd",
		"rustywind",
		"tailwindcss-language-server",
	},
	-- Shell base
	shell_base = {
		"bash-language-server",
		"shfmt",
		"shellcheck",
	},
	-- C/C++ base
	cpp_base = {
		"clangd",
		"clang-format",
		"cpplint",
		"codelldb", -- DAP adapter (shared with Rust)
	},
}

-- Helper to merge groups and extra tools
local function merge(...)
	local result = {}
	local seen = {}

	for _, list in ipairs({ ... }) do
		for _, item in ipairs(list) do
			if not seen[item] then
				seen[item] = true
				table.insert(result, item)
			end
		end
	end

	return result
end

-- ============================================================
-- FILETYPE → TOOLS MAP
-- ============================================================
local filetype_tools = {
	lua = { "lua-language-server", "stylua", "luacheck" },

	asm = { "asm-lsp", "asmfmt" },
	nasm = { "asm-lsp", "asmfmt" },

	c = groups.cpp_base,
	cpp = groups.cpp_base,

	javascript = groups.js_base,
	typescript = groups.js_base,
	javascriptreact = merge(groups.js_base, groups.jsx_extras),
	typescriptreact = merge(groups.js_base, groups.jsx_extras),

	html = groups.html_base,
	-- Angular HTML — detected dynamically below
	htmlangular = merge(groups.html_base, {
		"angular-language-server",
		"vtsls",
		"eslint-lsp",
		"eslint_d",
		"js-debug-adapter",
	}),

	css = { "css-lsp", "prettierd", "stylelint" },
	scss = { "css-lsp", "prettierd", "stylelint" },

	json = { "json-lsp", "prettierd", "jsonlint" },
	jsonc = { "json-lsp", "prettierd" },
	markdown = { "prettierd" },
	["markdown.mdx"] = { "prettierd" },
	svelte = merge(groups.html_base, { "svelte-language-server", "eslint-lsp", "eslint_d" }),

	python = { "basedpyright", "ruff" },

	bash = groups.shell_base,
	sh = groups.shell_base,
	zsh = groups.shell_base,

	go   = { "gopls", "goimports", "gomodifytags", "golangci-lint", "gofumpt", "delve" },
	rust = { "codelldb" }, -- rust-analyzer comes from the distro Rust profile, not Mason
	templ = { "gopls", "templ", "goimports", "tailwindcss-language-server", "rustywind" },

	dockerfile = { "dockerfile-language-server", "hadolint" },
	["yaml.docker-compose"] = { "docker-compose-language-service", "yamllint", "yamlfmt" },

	java = { "jdtls", "google-java-format", "checkstyle" },

	sql = { "sqls", "sqlfmt", "sqlfluff" },

	yaml = { "yaml-language-server", "yamllint", "yamlfmt" },
	["yaml.ansible"] = { "ansible-language-server", "ansible-lint", "yamllint", "yamlfmt" },
}

-- ============================================================
-- ANGULAR DETECTION
-- ============================================================
local function get_tools_for_ft(ft, bufnr)
	local tools = filetype_tools[ft] or {}

	-- For HTML-adjacent filetypes, check if this is an Angular project
	if ft == "html" or ft == "typescript" or ft == "javascript" then
		local bufname = vim.api.nvim_buf_get_name(bufnr)
		local dir = vim.fn.fnamemodify(bufname, ":h")
		local has_angular = angular_cache[dir]
		if has_angular == nil then
			has_angular = vim.fs.find("angular.json", {
				upward = true,
				follow = true,
				path = dir, -- start from file's dir
			})[1] ~= nil
			angular_cache[dir] = has_angular
		end

		if has_angular then
			tools = merge(tools, {
				"angular-language-server",
				"vtsls",
				"eslint-lsp",
			})
		end
	end

	return tools
end

-- ============================================================
-- AUTOCMD: install tools when filetype is detected
-- ============================================================
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("MasonAutoInstall", { clear = true }),
	callback = function(args)
		-- Skip special buffers
		if vim.bo[args.buf].buftype ~= "" then
			return
		end

		local tools = get_tools_for_ft(args.match, args.buf)

		if #tools > 0 then
			vim.schedule(function()
				install_tools(tools)
			end)
		end
	end,
})
