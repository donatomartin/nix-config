local parser = vim.fn.stdpath("data") .. "/site/parser/http.so"

if not vim.uv.fs_stat(parser) then
    local src = vim.fn.stdpath("data")
        .. "/site/pack/core/opt/tree-sitter-http/src"

    vim.fn.mkdir(vim.fs.dirname(parser), "p")

    local cmd = { "cc", "-O2", "-shared", "-fPIC", "-I" .. src }

    vim.list_extend(cmd, vim.fn.glob(src .. "/*.c", false, true))
    vim.list_extend(cmd, { "-o", parser })

    local result = vim.system(cmd, { text = true }):wait()
    assert(result.code == 0, result.stderr)
end

vim.treesitter.language.add("http")

-- Register Lua libraries using their actual installation paths
for _, plugin in ipairs(vim.pack.get()) do
  if plugin.spec.name == "xml2lua"
      or plugin.spec.name == "lua-mimetypes" then
    package.path = plugin.path .. "/?.lua;"
        .. plugin.path .. "/?/init.lua;"
        .. package.path
  end
end

-- Explicitly verify dependencies before loading rest.nvim
require("xml2lua")
require("mimetypes")

require("fidget").setup({})

vim.g.rest_nvim = {}

vim.pack.add({
  { src = "https://github.com/rest-nvim/rest.nvim" },
})
