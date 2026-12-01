return {
  "esmuellert/codediff.nvim",
  dependencies = { "MunifTanjim/nui.nvim" },
  cmd = "CodeDiff",
  keys = {
    {
      "<leader>gg",
      function()
        for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
          for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
            if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "codediff-explorer" then
              vim.api.nvim_set_current_tabpage(tab)
              return
            end
          end
        end
        vim.cmd("CodeDiff")
      end,
      desc = "Review changes",
    },
    {
      "<leader>gb",
      function()
        local base = vim.trim(vim.fn.system({ "git", "rev-parse", "--abbrev-ref", "origin/HEAD" }))
        if vim.v.shell_error ~= 0 then
          base = "main"
        end
        vim.cmd("CodeDiff " .. base .. "...")
      end,
      desc = "Review branch",
    },
    {
      "<leader>gh",
      function()
        local file = vim.fn.expand("%:p")
        local args = vim.fn.filereadable(file) == 1 and { "history", file } or { "history" }
        vim.cmd({ cmd = "CodeDiff", args = args })
      end,
      desc = "File history",
    },
    {
      "<leader>gp",
      function()
        vim.ui.input({ prompt = "PR number: " }, function(pr)
          if pr and pr:match("^%d+$") then
            vim.cmd("CodeDiff pr " .. pr)
          end
        end)
      end,
      desc = "Review PR",
    },
  },
  opts = {},
  init = function()
    local function review_file_path()
      if not package.loaded["codediff"] then
        return nil
      end
      local lifecycle = require("codediff.ui.lifecycle")
      local tab = vim.api.nvim_get_current_tabpage()
      local session = lifecycle.get_session(tab)
      if not session then
        return nil
      end
      local buf = vim.api.nvim_get_current_buf()
      local explorer = lifecycle.get_panel_view(tab)
      if explorer and explorer.bufnr == buf then
        local node = explorer.tree and explorer.tree:get_node()
        local data = node and node.data
        if data and data.path and data.path ~= "" and data.type ~= "group" and data.type ~= "directory" then
          return vim.fs.joinpath(data.git_root or explorer.git_root or session.git_root, data.path)
        end
      end
      local original, modified = lifecycle.get_paths(tab)
      local ref = buf == session.original_bufnr and original or modified
      ref = (ref and ref.absolute ~= "") and ref or original
      return ref and ref.absolute ~= "" and ref.absolute or nil
    end

    vim.keymap.set("n", "<C-g>", function()
      local path = review_file_path()
      if path then
        vim.api.nvim_echo({ { vim.fn.fnamemodify(path, ":~") } }, true, {})
      else
        vim.cmd("normal! " .. (vim.v.count > 0 and vim.v.count or "") .. "\7")
      end
    end, { desc = "Show file path" })

    vim.keymap.set("n", "yp", function()
      local path = review_file_path() or vim.fn.expand("%:p")
      if path == "" or not vim.uv.fs_stat(path) then
        vim.notify("No file path to copy", vim.log.levels.WARN)
        return
      end
      vim.fn.setreg("+", path)
      vim.fn.setreg('"', path)
      vim.api.nvim_echo({ { "Copied " .. vim.fn.fnamemodify(path, ":~") } }, false, {})
    end, { desc = "Copy file path" })

    vim.api.nvim_create_autocmd("FileType", {
      pattern = "codediff-explorer",
      callback = function(ev)
        vim.keymap.set("n", "e", "gf", { buffer = ev.buf, remap = true, desc = "Open file" })
      end,
    })
  end,
}
