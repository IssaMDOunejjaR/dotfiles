return {
	"ThePrimeagen/harpoon",
	branch = "harpoon2",
	dependencies = {
		"nvim-lua/plenary.nvim",
	},
	keys = {
		{ "<leader>m", function() require("harpoon"):list():add() end,  desc = "Harpoon: Mark file" },
		{ "<leader>c", function() require("harpoon"):list():next() end, desc = "Harpoon: Next file" },
		{ "<leader>C", function() require("harpoon"):list():prev() end, desc = "Harpoon: Previous file" },
	},
	config = function()
		require("harpoon"):setup()
	end,
}
