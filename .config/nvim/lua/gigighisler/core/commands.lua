vim.api.nvim_create_user_command("OpenInVSCode", function()
	local path = vim.fn.getcwd()
	vim.cmd("!code --reuse-window " .. path)
end, {})

vim.api.nvim_create_autocmd("FileType", {
	pattern = "gitcommit",
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.linebreak = true
		vim.opt_local.breakindent = true
	end,
})
