local fzf = require("fzf-lua")
local actions = require("fzf-lua.actions")
local path = require("fzf-lua.path")
local utils = require("utils")

local function opencode_send(selected, opts)
  if not selected or #selected == 0 then
    return
  end

  local items = vim.tbl_map(function(entry)
    local parsed = path.entry_to_file(entry, opts)
    if parsed.path and parsed.path ~= "" then
      local payload = { path = parsed.path }
      if parsed.line and parsed.line > 0 then
        payload.from = { parsed.line, math.max((parsed.col or 1) - 1, 0) }
      end
      return require("opencode").format(payload)
    end
    return entry
  end, selected)

  require("opencode").prompt(table.concat(items, ", ") .. " ")
end

local function open_parent(selected, opts)
  if not selected or #selected == 0 then
    return
  end

  local parsed = path.entry_to_file(selected[1], opts)
  if parsed.path and parsed.path ~= "" then
    require("oil").open(vim.fs.dirname(parsed.path))
  end
end

fzf.setup({

  winopts = {
    on_create = function(e)
      vim.keymap.set({ "n", "t" }, "<A-i>", function()
        vim.api.nvim_chan_send(vim.bo[e.bufnr].channel, "\27i")
      end, {
        buffer = e.bufnr,
        nowait = true,
        desc = "Toggle ignored files",
      })
    end,
    border = "rounded",
    preview = {
      default = "builtin", -- Treesitter/LSP syntax highlighting in previews
      border = "rounded",
      layout = "horizontal",
    },
  },

  keymap = {
    builtin = {
      true, -- inherit defaults
      ["<C-u>"] = "preview-page-up",
      ["<C-d>"] = "preview-page-down",
    },
    fzf = {
      true,
      ["ctrl-u"] = "preview-page-up",
      ["ctrl-d"] = "preview-page-down",
    },
  },

  -- Global `<A-a>` action across pickers
  actions = {
    files = {
      true,
      ["ctrl-q"] = actions.file_sel_to_qf,
      ["alt-a"] = opencode_send,
      ["ctrl-o"] = open_parent,
    },
    buffers = {
      true,
      ["alt-a"] = opencode_send,
    },
  },

  grep = {
    rg_opts = "--column --line-number --no-heading --color=always --smart-case --max-columns=4096 --pcre2 --multiline -e",
    actions = {
      ["alt-a"] = opencode_send,
    },
  },

  helptags = {
    actions = {
      ["enter"] = actions.help,
    },
  },

  -- Syntax-highlighted git diff preview
  git = {
    diff = {
      previewer = "builtin",
    },
  },
})

-- Optional: use fzf-lua for `vim.ui.select` (replaces snacks.input/select UI)
fzf.register_ui_select()

utils.enableMappings({

  -- Picker Find
  { "<leader>fw",  function() fzf.live_grep() end,                               desc = "Grep" },
  { "<leader>fb",  function() fzf.buffers() end,                                 desc = "Buffers" },
  { "<leader>fc",  function() fzf.files({ cwd = vim.fn.stdpath("config") }) end, desc = "Find Config File" },
  { "<leader>ff",  function() fzf.files() end,                                   desc = "Find Files" },
  { "<leader>fg",  function() fzf.git_diff() end,                                desc = "Git Diff (Hunks)" },
  { "<leader>fG",  function() fzf.git_files() end,                               desc = "Find Git Files" },
  { "<leader>fp",  function() fzf.zoxide() end,                                  desc = "Projects (Zoxide)" },
  { "<leader>fo",  function() fzf.oldfiles() end,                                desc = "Recent" },
  { "<leader>fh",  function() fzf.helptags() end,                                desc = "Help Pages" },

  -- Picker Git
  { "<leader>gbb", function() fzf.git_branches() end,                            desc = "Git Branches" },
  { "<leader>gl",  function() fzf.git_commits() end,                             desc = "Git Log" },
  { "<leader>gL",  function() fzf.git_bcommits() end,                            desc = "Git Log Line / Buffer" },
  { "<leader>gs",  function() fzf.git_status() end,                              desc = "Git Status" },
  { "<leader>gS",  function() fzf.git_stash() end,                               desc = "Git Stash" },
  { "<leader>gf",  function() fzf.git_bcommits() end,                            desc = "Git Log File" },

  -- Picker Search
  { '<leader>s"',  function() fzf.registers() end,                               desc = "Registers" },
  { '<leader>s/',  function() fzf.search_history() end,                          desc = "Search History" },
  { "<leader>sa",  function() fzf.autocmds() end,                                desc = "Autocmds" },
  { "<leader>sb",  function() fzf.blines() end,                                  desc = "Buffer Lines" },
  { "<leader>sw",  function() fzf.grep_cword() end,                              desc = "Visual selection or word", mode = "n" },
  { "<leader>sw",  function() fzf.grep_visual() end,                             desc = "Visual selection or word", mode = "x" },
  { "<leader>sB",  function() fzf.lines() end,                                   desc = "Grep Open Buffers" },
  { "<leader>sc",  function() fzf.command_history() end,                         desc = "Command History" },
  { "<leader>sC",  function() fzf.commands() end,                                desc = "Commands" },
  { "<leader>sd",  function() fzf.diagnostics_workspace() end,                   desc = "Diagnostics" },
  { "<leader>sD",  function() fzf.diagnostics_document() end,                    desc = "Buffer Diagnostics" },
  { "<leader>sH",  function() fzf.highlights() end,                              desc = "Highlights" },
  { "<leader>si",  function() fzf.awesome_colorschemes() end,                    desc = "Icons / Extras" },
  { "<leader>sj",  function() fzf.jumps() end,                                   desc = "Jumps" },
  { "<leader>sk",  function() fzf.keymaps() end,                                 desc = "Keymaps" },
  { "<leader>sl",  function() fzf.loclist() end,                                 desc = "Location List" },
  { "<leader>sm",  function() fzf.marks() end,                                   desc = "Marks" },
  { "<leader>sM",  function() fzf.manpages() end,                                desc = "Man Pages" },
  { "<leader>sq",  function() fzf.quickfix() end,                                desc = "Quickfix List" },
  { "<leader>sR",  function() fzf.resume() end,                                  desc = "Resume" },
  { "<leader>su",  function() fzf.undotree() end,                                desc = "Undo History" },
  { "<leader>uC",  function() fzf.colorschemes() end,                            desc = "Colorschemes" },

  -- Picker LSP
  { "gd",          function() fzf.lsp_definitions() end,                         desc = "Goto Definition" },
  { "gD",          function() fzf.lsp_declarations() end,                        desc = "Goto Declaration" },
  { "gr",          function() fzf.lsp_references() end,                          desc = "References" },
  { "gI",          function() fzf.lsp_implementations() end,                     desc = "Goto Implementation" },
  { "gy",          function() fzf.lsp_typedefs() end,                            desc = "Goto T[y]pe Definition" },
})
