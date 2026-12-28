return {
	"anomalyco/blood",
	config = function(plugin)
		vim.opt.rtp:append(plugin.dir .. "/editors/nvim")
	end,
}
