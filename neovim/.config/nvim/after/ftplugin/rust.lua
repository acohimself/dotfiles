-- Inlay hints are on by default in Rust buffers; <leader>th toggles them.
vim.lsp.inlay_hint.enable(true, { bufnr = 0 })
vim.keymap.set("n", "<leader>th", function()
	vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 })
end, { buffer = true, desc = "[T]oggle inlay [H]ints" })

-- rust-analyzer's hint refresh can fail with "content modified" while it's still
-- indexing, and nvim doesn't retry, so hints stay blank until the next edit. Ask
-- again once a burst of work has finished, leaving toggled-off buffers alone.
local refresh_generation = 0
vim.api.nvim_create_autocmd("LspProgress", {
	group = vim.api.nvim_create_augroup("rust-inlay-hint-refresh", { clear = true }),
	callback = function(event)
		local client = vim.lsp.get_client_by_id(event.data.client_id)
		local value = event.data.params.value
		if not client or client.name ~= "rust_analyzer" or type(value) ~= "table" or value.kind ~= "end" then
			return
		end

		refresh_generation = refresh_generation + 1
		local generation = refresh_generation
		vim.defer_fn(function()
			if generation ~= refresh_generation then
				return
			end
			for bufnr in pairs(client.attached_buffers) do
				if vim.api.nvim_buf_is_loaded(bufnr) and vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }) then
					vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
				end
			end
		end, 500)
	end,
})

-- <leader>ce: show the compiler's message and the long explanation for the
-- Rust error or clippy lint under the cursor. Press again to enter the float
-- (to scroll), and q to close it.

local function explain_command(diagnostic)
	local code = diagnostic.code and tostring(diagnostic.code)
	if not code then
		return nil
	end
	if code:match("^E%d+$") then
		return { "rustc", "--explain", code }
	end
	local lint = code:match("^clippy::(.+)$") or (diagnostic.source == "clippy" and code)
	return lint and { "cargo", "clippy", "--explain", lint } or nil
end

-- Prefer a diagnostic covering the cursor, then the most severe on the line.
local function diagnostic_at_cursor()
	local cursor = vim.api.nvim_win_get_cursor(0)
	local line, col = cursor[1] - 1, cursor[2]
	local diagnostics = vim.diagnostic.get(0, { lnum = line })
	local function covers(d)
		return d.col <= col and col < (d.end_col or d.col + 1)
	end
	table.sort(diagnostics, function(a, b)
		if covers(a) ~= covers(b) then
			return covers(a)
		end
		return a.severity < b.severity
	end)
	return diagnostics[1]
end

-- rustc's examples use bare code fences, which wouldn't be highlighted as Rust.
local function highlight_fences(lines)
	local in_code = false
	for i, line in ipairs(lines) do
		if line:match("^```") then
			if not in_code and line == "```" then
				lines[i] = "```rust"
			end
			in_code = not in_code
		end
	end
	return lines
end

local function show(diagnostic, explanation)
	local data = diagnostic.user_data and diagnostic.user_data.lsp and diagnostic.user_data.lsp.data
	local message = data and data.rendered or diagnostic.message

	local lines = { "```text" }
	vim.list_extend(lines, vim.split(vim.trim(message), "\n"))
	table.insert(lines, "```")
	if explanation then
		vim.list_extend(lines, { "", "---", "" })
		vim.list_extend(lines, highlight_fences(vim.split(vim.trim(explanation), "\n")))
	end

	vim.lsp.util.open_floating_preview(lines, "markdown", {
		border = "rounded",
		focus_id = "rust_explain",
		max_width = 90,
		max_height = 30,
		title = diagnostic.code and (" " .. tostring(diagnostic.code) .. " ") or nil,
	})
end

vim.keymap.set("n", "<leader>ce", function()
	local diagnostic = diagnostic_at_cursor()
	if not diagnostic then
		vim.notify("No diagnostic on this line", vim.log.levels.INFO)
		return
	end

	local command = explain_command(diagnostic)
	if not command or vim.fn.executable(command[1]) == 0 then
		show(diagnostic)
		return
	end

	-- Run from the file's directory so a project's rust-toolchain.toml applies.
	vim.system(command, { text = true, cwd = vim.fn.expand("%:p:h") }, function(result)
		vim.schedule(function()
			show(diagnostic, result.code == 0 and result.stdout or nil)
		end)
	end)
end, { buffer = true, desc = "[C]ode: [E]xplain Rust error" })
