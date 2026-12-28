return {
	"folke/flash.nvim",
	keys = {
		{ "<C-s>", mode = { "n", "v" }, function() require("flash").jump() end, desc = "Flash: Jump to word" },
	},
	opts = {
		label = {
			-- show the label on the left side (instead of right)
			side = "left",
		},
	},
}
