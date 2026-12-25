local utils = require("utils")
local Server = require("opencode.server")
local Promise = require("opencode.promise")

local selected_sessions = {}
local original_resolve_session = Server.resolve_session

function Server:resolve_session()
  local session = selected_sessions[vim.fn.getcwd()]

  if session then
    return Promise.new(function(resolve)
      resolve(session)
    end)
  end

  return original_resolve_session(self)
end

local function select_session()
  local cwd = vim.fn.getcwd()

  require("opencode.server.discovery").get()
      :next(function(server)
        return server:get_sessions()
      end)
      :next(function(sessions)
        vim.schedule(function()
          vim.ui.select(sessions, {
            prompt = "OpenCode sessions",
            format_item = function(session)
              local active = selected_sessions[cwd]
              local prefix = active and active.id == session.id
                  and "* " or "  "

              return prefix .. (session.title or session.id)
            end,
          }, function(session)
            if not session then return end

            selected_sessions[cwd] = session

            vim.notify(
              "OpenCode session: " .. (session.title or session.id)
            )
          end)
        end)
      end)
      :catch(function(err)
        vim.notify(tostring(err), vim.log.levels.ERROR)
      end)
end

local function show_session()
  local session = selected_sessions[vim.fn.getcwd()]

  if not session then
    vim.notify(
      "OpenCode: automatic session selection",
      vim.log.levels.INFO
    )
    return
  end

  vim.notify(
    string.format(
      "Title: %s\nID: %s",
      session.title or "Untitled",
      session.id
    ),
    vim.log.levels.INFO,
    { title = "OpenCode target session" }
  )
end

vim.api.nvim_create_user_command(
  "OpenCodeSession",
  show_session,
  { desc = "Show OpenCode target session" }
)

utils.enableMappings({
  { "<leader>oa", function() require("opencode").ask("@this: ") end,                       desc = "Ask OpenCode",                 mode = { "n", "x" } },
  { "<leader>os", function() require("opencode").select() end,                             desc = "Select OpenCode",              mode = { "n", "x" } },
  { "<leader>of", function() require("opencode").ask("@buffer: ") end,                     desc = "Ask OpenCode about file",      mode = { "n" }, },
  { "go",         function() return require("opencode").operator("@this: ...") end,        desc = "Ask OpenCode about range",     expr = true,        mode = { "n", "x" }, },
  { "goo",        function() return require("opencode").operator("@this: ...") .. "_" end, desc = "Ask OpenCode about line",      expr = true,        mode = { "n" }, },
  { "<leader>ol", select_session,                                                          desc = "List OpenCode sessions",       mode = { "n" }, },
  { "<leader>ot", show_session,                                                            desc = "Show OpenCode target session", mode = { "n" }, },
})
