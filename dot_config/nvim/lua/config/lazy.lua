local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
	local lazyrepo = "https://github.com/folke/lazy.nvim.git"
	local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })

	if vim.v.shell_error ~= 0 then
		vim.api.nvim_echo({
			{ "Failed to clone lazy.nvim:\n", "ErrorMsg" },
			{ out, "WarningMsg" },
			{ "\nPress any key to exit..." },
		}, true, {})

		vim.fn.getchar()

		os.exit(1)
	end
end

vim.opt.rtp:prepend(lazypath)

require("config.globals")
require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.cmds")

require("lazy").setup({
	spec = {
		{ import = "plugins" },
	},
	ui = {
		border = "single",
	},
	change_detection = {
		notify = false,
	},
	rtp = {
		disabled_plugins = {
			"netrw",
			"netrwPlugin",
			"gzip",
			"tar",
			"tarPlugin",
			"zip",
			"zipPlugin",
			"tohtml",
			"tutor",
			"rplugin",
		},
	},
	-- Disabled: the startup check synchronously spawns git for version-pinned
	-- plugins. Update plugins manually with :Lazy sync / :Lazy check.
	checker = { enabled = false },
})
