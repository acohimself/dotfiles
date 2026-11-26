return {
	"saecki/crates.nvim",
	ft = { "rust", "toml" },
	opts = {
		-- Runs in-process and feeds completion and code actions through LSP.
		-- Hover stays off: its handler never replies, which would stop K from
		-- showing taplo's docs. Use <leader>Cp for the crate popup instead.
		lsp = {
			enabled = true,
			actions = true,
			completion = true,
		},
		completion = {
			crates = { enabled = true },
		},
	},
	config = function(_, opts)
		local crates = require("crates")
		crates.setup(opts)
		crates.show()
	end,
}
