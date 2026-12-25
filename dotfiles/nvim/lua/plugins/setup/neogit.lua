local utils = require("utils")
local neogit = require("neogit")

neogit.setup({
  kind = "replace",
  commit_editor = { king = "replace" },
  log_view = { king = "replace" },
  commit_view = { king = "replace" },
  reflog_view = { king = "replace" },
  refs_view = { king = "replace" },
  commit_select_view = { king = "replace" },
  stash = { king = "replace" },
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "Neogit*",
  callback = function(event)
    vim.bo[event.buf].bufhidden = "hide"
  end,
})

utils.enableMappings({
  { "<leader>gg", neogit.open, desc = "Neogit open" }
})
