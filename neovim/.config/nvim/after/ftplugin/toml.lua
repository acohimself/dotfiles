if vim.fn.expand("%:t") ~= "Cargo.toml" then
	return
end

-- Call through a function so crates.nvim is only required when a key is pressed.
local function map(keys, action, desc)
	vim.keymap.set("n", keys, function()
		require("crates")[action]()
	end, { buffer = true, desc = desc })
end

map("<leader>Cp", "show_popup", "Crate [P]opup")
map("<leader>Cv", "show_versions_popup", "Crate [V]ersions")
map("<leader>Cf", "show_features_popup", "Crate [F]eatures")
map("<leader>Cd", "show_dependencies_popup", "Crate [D]ependencies")

map("<leader>Cu", "update_crate", "[U]pdate crate (compatible)")
map("<leader>CU", "upgrade_crate", "[U]pgrade crate (latest)")
map("<leader>Ca", "update_all_crates", "Update [a]ll crates (compatible)")
map("<leader>CA", "upgrade_all_crates", "Upgrade [A]ll crates (latest)")

map("<leader>CD", "open_documentation", "Open [D]ocs")
map("<leader>Cc", "open_crates_io", "Open [c]rates.io")
map("<leader>CR", "open_repository", "Open [R]epository")
