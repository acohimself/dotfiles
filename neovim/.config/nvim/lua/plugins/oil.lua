return {
	"stevearc/oil.nvim",
	---@module 'oil'
	---@type oil.SetupOpts
	-- Load at startup so oil replaces netrw for directories (e.g. `nvim .`)
	lazy = false,
	opts = {
		view_options = {
			show_hidden = true, -- show hidden files by default
		},
	},
	keys = {
		{ "-", "<CMD>Oil<CR>", desc = "Open parent directory" },
	},
}
