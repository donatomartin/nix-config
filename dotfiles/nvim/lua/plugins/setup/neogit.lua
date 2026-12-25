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
  git_services = {
    ["devops.unicaja.es"] = {
      commit = "https://devops.unicaja.es/bitbucket/projects/GCPC/repos/${repository}/commits/${oid}",
      tree = "https://devops.unicaja.es/bitbucket/projects/GCPC/repos/${repository}/browse?at=refs/heads/${branch_name}",
      pull_request = "https://devops.unicaja.es/bitbucket/projects/GCPC/repos/${repository}/pull-requests?create&sourceBranch=refs/heads/${branch_name}&targetBranch=refs%2Fheads%2Fdevelop",
    },
  }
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
