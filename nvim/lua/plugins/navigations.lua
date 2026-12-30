return {
	{
		"stevearc/oil.nvim",
		dependencies = {
			"nvim-tree/nvim-web-devicons",
		},
		config = function()
			require("oil").setup({
				watch_for_changes = true,
				keymaps = {
					-- oil binds these to select_split/refresh; keep them as window navigation
					["<C-h>"] = false,
					["<C-l>"] = false,
				},
			})
		end,
	},

	{
		"numToStr/Navigator.nvim",
		config = function()
			vim.keymap.set({ "n", "t" }, "<Char-0xB0>", "<CMD>NavigatorLeft<CR>")
			vim.keymap.set({ "n", "t" }, "<Char-0xB5>", "<CMD>NavigatorLeft<CR>")
			vim.keymap.set({ "n", "t" }, "<Char-0xB1>", "<CMD>NavigatorDown<CR>")
			vim.keymap.set({ "n", "t" }, "<Char-0xB2>", "<CMD>NavigatorUp<CR>")
			vim.keymap.set({ "n", "t" }, "<Char-0xB3>", "<CMD>NavigatorRight<CR>")
			require("Navigator").setup({ mux = require("config.navigator_rex").mux() })
		end,
	},
}
