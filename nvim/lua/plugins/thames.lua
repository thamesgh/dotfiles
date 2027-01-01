return {
	{
		"folke/snacks.nvim",
		opts = {
			indent = { enabled = false },
			terminal = {
				win = {
					position = "float",
					border = "rounded",
				},
			},
			picker = {
				sources = {
					explorer = {
						layout = {
							layout = {
								position = "right",
							},
						},
					},
				},
			},
		},
	},
	{
		"mfussenegger/nvim-lint",
		opts = {
			linters_by_ft = {
				markdown = {},
			},
		},
	},
	{
		"christoomey/vim-tmux-navigator",
		cmd = {
			"TmuxNavigateLeft",
			"TmuxNavigateDown",
			"TmuxNavigateUp",
			"TmuxNavigateRight",
			"TmuxNavigatePrevious",
			"TmuxNavigatorProcessList",
		},
		keys = {
			{ "<c-h>", "<cmd><C-U>TmuxNavigateLeft<cr>" },
			{ "<c-j>", "<cmd><C-U>TmuxNavigateDown<cr>" },
			{ "<c-k>", "<cmd><C-U>TmuxNavigateUp<cr>" },
			{ "<c-l>", "<cmd><C-U>TmuxNavigateRight<cr>" },
			{ "<c-\\>", "<cmd><C-U>TmuxNavigatePrevious<cr>" },
		},
	},
	{
		"stevearc/conform.nvim",
		opts = {
			formatters_by_ft = {
				typescript = { "prettier" },
				typescriptreact = { "prettier" },
			},
			format_on_save = { timeout_ms = 500, lsp_fallback = true },
		},
	},
	{
		"nvim-treesitter/nvim-treesitter",
		init = function()
			vim.api.nvim_create_autocmd("User", {
				pattern = "TSUpdate",
				callback = function()
					require("nvim-treesitter.parsers").blood = {
						install_info = { url = "https://github.com/anomalyco/tree-sitter-blood" },
					}
				end,
			})
		end,
		opts = { ensure_installed = { "blood" } },
	},
	{
		"anomalyco/blood",
		lazy = false,
		config = function(plugin)
			vim.opt.rtp:append(plugin.dir .. "/editors/nvim")
			vim.cmd("runtime! ftdetect/blood.lua")
		end,
	},
}
