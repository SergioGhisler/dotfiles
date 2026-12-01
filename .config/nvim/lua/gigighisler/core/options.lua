vim.cmd("let g:netrw_liststyle = 3")
--vim.cmd("colorscheme onedark")
local opt = vim.opt

--colorscheme
opt.relativenumber = true
opt.number = true

-- tabs & indentation
opt.tabstop = 2 -- 2 spaces for tabs (prettier default)
opt.shiftwidth = 2 -- 2 spaces for indent width
opt.expandtab = true -- expand tab to spaces
opt.autoindent = true -- copy indent from current line when starting new one

opt.wrap = false

-- search settings
opt.ignorecase = true -- ignore case when searching
opt.smartcase = true -- if you include mixed case in your search, assumes you want case-sensitive

opt.cursorline = true

-- turn on termguicolors for tokyonight colorscheme to work
-- (have to use iterm2 or any other true color terminal)
opt.termguicolors = true
opt.background = "dark" -- colorschemes that can be light or dark will be made dark
opt.signcolumn = "yes" -- show sign column so that text doesn't shift

-- backspace
opt.backspace = "indent,eol,start" -- allow backspace on indent, end of line or insert mode start position

-- clipboard
opt.clipboard:append("unnamedplus") -- use system clipboard as default register

local osc52 = require("vim.ui.clipboard.osc52")
local function paste_from_unnamed()
  return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") }
end
vim.g.clipboard = {
  name = "OSC 52",
  copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
  paste = { ["+"] = paste_from_unnamed, ["*"] = paste_from_unnamed },
}

vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function()
    local event = vim.v.event
    if event.operator ~= "y" then
      return
    end
    local lines = #event.regcontents
    local summary
    if event.regtype == "V" then
      summary = lines == 1 and "1 line" or (lines .. " lines")
    elseif lines > 1 then
      summary = lines .. " lines"
    else
      summary = #event.regcontents[1] .. " chars: " .. event.regcontents[1]:sub(1, 60)
    end
    vim.schedule(function()
      vim.api.nvim_echo({ { "Copied " .. summary } }, false, {})
    end)
  end,
})

-- split windows
opt.splitright = true -- split vertical window to the right
opt.splitbelow = true -- split horizontal window to the bottom

-- turn off swapfile
opt.swapfile = false

opt.cmdheight = 0
require("vim._core.ui2").enable({})
