if vim.env.HERDR_ENV ~= "1" or not vim.env.HERDR_PANE_ID then
	return
end

local state_dir = vim.fs.joinpath(vim.fn.stdpath("state"), "herdr")
local state_key = vim.env.HERDR_PANE_ID:gsub("[^%w_.-]", "_")
local state_file = vim.fs.joinpath(state_dir, "current-buffer-" .. state_key)

vim.fn.mkdir(state_dir, "p")

local function report_current_buffer()
	local buffer = vim.api.nvim_get_current_buf()
	local path = ""

	if vim.bo[buffer].buftype == "" then
		path = vim.api.nvim_buf_get_name(buffer)
	end

	if path == "" then
		vim.fn.writefile({}, state_file)
	else
		vim.fn.writefile({ vim.fs.normalize(path) }, state_file)
	end
end

local group = vim.api.nvim_create_augroup("HerdrCurrentBuffer", { clear = true })

vim.api.nvim_create_autocmd({ "BufEnter", "BufFilePost", "WinEnter", "FocusGained" }, {
	group = group,
	callback = report_current_buffer,
})

vim.api.nvim_create_autocmd("VimLeavePre", {
	group = group,
	callback = function()
		vim.fn.delete(state_file)
	end,
})

vim.schedule(report_current_buffer)
