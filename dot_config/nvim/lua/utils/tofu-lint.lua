-- `tofu validate` reads a whole module from disk, not the current buffer.
return {
	cmd = "tofu",
	args = {
		function()
			return "-chdir=" .. vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":p:h")
		end,
		"validate",
		"-json",
		"-lint=all",
	},
	stdin = false,
	append_fname = false,
	stream = "stdout",
	ignore_exitcode = true,
	parser = function(output, bufnr)
		local ok, decoded = pcall(vim.json.decode, output)
		if not ok or type(decoded) ~= "table" then
			vim.notify_once("OpenTofu lint: could not read validation output", vim.log.levels.WARN)
			return {}
		end

		local path = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":p")
		local dir = vim.fn.fnamemodify(path, ":h")
		local diagnostics = {}
		for _, item in ipairs(decoded.diagnostics or {}) do
			local range = type(item.range) == "table" and item.range or nil
			local filename = range and range.filename
			local file_path = filename and (vim.startswith(filename, "/") and filename or dir .. "/" .. filename)
			local matches = file_path and vim.fn.fnamemodify(file_path, ":p") == path
			-- The experimental notice has no location and would appear on every run.
			if (matches or not range) and item.summary ~= "Experimental linting enabled" then
				local start = range and range.start or { line = 1, column = 1 }
				local finish = range and range["end"] or start
				table.insert(diagnostics, {
					lnum = start.line - 1,
					col = start.column - 1,
					end_lnum = finish.line - 1,
					end_col = finish.column - 1,
					severity = item.severity == "error" and vim.diagnostic.severity.ERROR
						or vim.diagnostic.severity.WARN,
					source = "tofu validate",
					message = item.summary .. (item.detail and " - " .. item.detail or ""),
				})
			end
		end
		return diagnostics
	end,
}
