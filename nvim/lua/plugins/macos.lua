return {
	{
		"LazyVim/LazyVim",
		opts = {
			colorscheme = "cyberdream",
		},
	},
	{
		"scottmckendry/cyberdream.nvim",
		lazy = false,
		priority = 1000,
		opts = {
			variant = "auto",
			highlights = {
				CursorLine = { bg = "NONE" },
				Visual = { bg = "#fff3a8", fg = "#16181a" },
				Search = { bg = "#fff3a8", fg = "#16181a" },
				IncSearch = { bg = "#fff3a8", fg = "#16181a" },
				CurSearch = { bg = "#fff3a8", fg = "#16181a", bold = true },
				LspReferenceText = { bg = "#e8e8e8", fg = "#16181a" },
				LspReferenceRead = { bg = "#e8e8e8", fg = "#16181a" },
				LspReferenceWrite = { bg = "#e8e8e8", fg = "#16181a" },
			},
		},
	},
	{ "projekt0n/github-nvim-theme", name = "github-theme" },
	{
		"folke/tokyonight.nvim",
		opts = {
			transparent = true,
			styles = {
				sidebars = "transparent",
				floats = "transparent",
			},
		},
	},
}
