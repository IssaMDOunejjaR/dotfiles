return {
	"neovim/nvim-lspconfig",
	-- Deferred to the first file open so empty sessions don't pay for
	-- lspconfig + Mason + blink setup.
	-- blink.cmp must be set up BEFORE capabilities are merged into
	-- vim.lsp.config — hence it is a dependency (lazy loads deps first).
	event = { "BufReadPre", "BufNewFile" },
	dependencies = {
		{ "mason-org/mason.nvim", opts = {
			ui = {
				border = "single",
			},
		} },
		"mason-org/mason-lspconfig.nvim",
		-- Required for require("vtsls").commands.* in the vtsls on_attach below
		"yioneko/nvim-vtsls",
		"saghen/blink.cmp",
	},
	config = function()
		local excluded = { "rust_analyzer" } -- provided by the distro, not Mason
		if not require("utils.toolchain").java_ready() then
			table.insert(excluded, "jdtls")
		end
		require("mason-lspconfig").setup({ ensure_installed = {}, automatic_enable = { exclude = excluded } })

		if vim.fn.executable("rust-analyzer") == 1 and vim.fn.executable("rustc") == 1 then
			vim.lsp.enable("rust_analyzer")
		else
			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("RustToolchainHint", { clear = true }),
				pattern = "rust",
				callback = function()
					vim.notify_once(
						"Rust LSP paused: run setup/install.sh --rust, then restart Neovim.",
						vim.log.levels.WARN
					)
				end,
			})
		end

		-- Merge blink.cmp capabilities into every LSP server so completion
		-- works correctly even in edge cases not covered by automatic_enable.
		vim.lsp.config("*", {
			capabilities = require("blink.cmp").get_lsp_capabilities(),
		})

		vim.lsp.config("bashls", {
			filetypes = { "bash", "sh", "zsh" },
		})

		vim.lsp.config("html", {
			filetypes = { "html", "htmlangular", "templ" },
		})

		vim.lsp.config("emmet_language_server", {
			filetypes = {
				"html",
				"htmlangular",
				"templ",
				"javascriptreact",
				"typescriptreact",
				"css",
				"scss",
			},
		})

		-- Explicit filetypes so templ and Angular templates get Tailwind completion.
		-- mason-lspconfig defaults do not include templ or htmlangular.
		vim.lsp.config("tailwindcss", {
			filetypes = {
				"html",
				"htmlangular",
				"templ",
				"javascript",
				"typescript",
				"javascriptreact",
				"typescriptreact",
				"svelte",
				"vue",
				"css",
				"scss",
			},
		})

		vim.lsp.config("vtsls", {
			on_attach = function(_, bufnr)
				vim.keymap.set("n", "gS", function()
					require("vtsls").commands.goto_source_definition(0)
				end, {
					buf = bufnr,
					desc = "LSP: Go to Source Definition",
				})
			end,
		})

		vim.lsp.config("gopls", {
			settings = {
				gopls = {
					gofumpt = true, -- stricter formatting (requires gofumpt installed)
					analyses = {
						unusedparams = true,
						unusedvariable = true,
						shadow = true,
					},
					staticcheck = true, -- enables staticcheck analyses
					hints = {
						assignVariableTypes = true,
						compositeLiteralFields = true,
						constantValues = true,
						functionTypeParameters = true,
						parameterNames = true,
						rangeVariableTypes = true,
					},
				},
			},
		})

		vim.lsp.config("lua_ls", {
			settings = {
				Lua = {
					runtime = {
						version = "LuaJIT",
					},
					workspace = {
						checkThirdParty = false, -- stops "Do you want to configure" prompts
						maxPreload = 2000,
						preloadFileSize = 3000, -- lua-ls ships meta files up to ~2.5 MB (UnityEngine.lua)
						ignoreDir = {
							vim.fn.stdpath("data") .. "/mason",
							vim.fn.stdpath("data") .. "/lazy",
						},
					},
					-- lazydev.nvim handles vim.* globals — no need for globals = { "vim" } here
					diagnostics = {
						globals = {},
					},
					misc = {
						logLevel = "warning",
					},
					telemetry = {
						enable = false,
					},
				},
			},
		})

		vim.lsp.config("blood", {
			cmd = { "blood", "lsp" },
			filetypes = { "blood" },
			root_dir = function(bufnr, on_dir)
				local name = vim.api.nvim_buf_get_name(bufnr)
				local root = vim.fs.root(name, "workspace.blood")
					or vim.fs.root(name, "package.blood")
					or vim.fs.root(name, ".git")
				if root then
					on_dir(root)
				end
			end,
		})

		vim.lsp.enable("blood")
	end,
}
