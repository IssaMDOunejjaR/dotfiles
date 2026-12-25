-- Run with: nvim --headless -u NONE -l setup/tests/test_tofu_lint.lua <checkout> <nvim-lint path>
local root, lint_path = assert(arg[1]), assert(arg[2])
vim.opt.runtimepath:prepend(root .. "/dot_config/nvim")
vim.opt.runtimepath:append(lint_path)
vim.o.eventignore = ""
vim.cmd("filetype on")

local dir = vim.fn.tempname()
vim.fn.mkdir(dir, "p")
local main = dir .. "/main.tf"
local other = dir .. "/other.tf"
vim.fn.writefile({ 'variable "unused" {', '  default = "value"', "}" }, main)
vim.fn.writefile({ 'variable "second" {', "  type = string", "}" }, other)

dofile(root .. "/dot_config/nvim/lua/plugins/lint.lua").config()
vim.cmd.edit(vim.fn.fnameescape(main))
local main_buf = vim.api.nvim_get_current_buf()
assert(vim.bo.filetype == "terraform")
vim.api.nvim_exec_autocmds("BufReadPost", { buffer = main_buf })

local lint = require("lint")
assert(
	vim.wait(10000, function()
		local ns = lint.get_namespace("tofu_lint")
		return ns and #vim.diagnostic.get(main_buf, { namespace = ns }) >= 2
	end, 50),
	"OpenTofu lint diagnostics did not arrive"
)
local ns = lint.get_namespace("tofu_lint")
local diagnostics = vim.diagnostic.get(main_buf, { namespace = ns })
assert(#diagnostics == 2, "diagnostics from other files or the experimental notice leaked into main.tf")
assert(diagnostics[1].lnum == 0 and diagnostics[1].severity == vim.diagnostic.severity.WARN)

vim.cmd.edit(vim.fn.fnameescape(other))
local other_buf = vim.api.nvim_get_current_buf()
vim.api.nvim_exec_autocmds("BufReadPost", { buffer = other_buf })
assert(
	vim.wait(10000, function()
		return #vim.diagnostic.get(other_buf, { namespace = ns }) == 1
	end, 50),
	"other.tf did not receive its own diagnostic"
)
assert(vim.diagnostic.get(other_buf, { namespace = ns })[1].message:find("second", 1, true))

-- Saving a buffer reruns lint; the warning should disappear once it is used.
vim.api.nvim_buf_set_lines(other_buf, -1, -1, false, { "", 'output "test" {', "  value = var.second", "}" })
vim.cmd.write()
assert(
	vim.wait(10000, function()
		return #vim.diagnostic.get(other_buf, { namespace = ns }) == 0
	end, 50),
	"diagnostic was not cleared after saving"
)

print("OpenTofu lint checks passed: diagnostics, file isolation, and save refresh.")
