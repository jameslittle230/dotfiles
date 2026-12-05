-- Markdoc support: treesitter parsers from my grammar fork, filetype rules, and
-- the language server built from my fork. Called from init.lua.
local M = {}

-- Call right after nvim-treesitter is added, before anything loads its parser list.
function M.setup_treesitter()
  -- nvim-treesitter reloads its parser registry on install/update.
  vim.api.nvim_create_autocmd("User", {
    pattern = "TSUpdate",
    callback = function()
      local parsers = require("nvim-treesitter.parsers")
      for language, directory in pairs({
        markdoc = "tree-sitter-markdoc",
        markdoc_inline = "tree-sitter-markdoc-inline",
      }) do
        parsers[language] = {
          install_info = {
            url = "https://github.com/jil-stripe/treesitter-markdoc",
            revision = "ffb9468a5afed361e60ee04fbcf2bf15a1f46f83",
            location = directory,
            queries = directory .. "/queries",
          },
        }
      end
      parsers.markdoc.requires = { "markdoc_inline" }
    end,
  })

  -- Use Markdoc syntax for .md files while retaining Markdown filetype settings.
  vim.treesitter.language.register("markdoc", "markdown")
  vim.filetype.add({ extension = { markdoc = "markdoc", mdoc = "markdoc", mdx = "markdoc" } })
end

-- Install/build the language server and configure markdoc_ls. Not enabled here:
-- lua/platform.lua or lua/local.lua adds a root_dir and initialization options
-- for the projects that use it, then enables it.
function M.setup_lsp()
  vim.api.nvim_create_autocmd("PackChanged", {
    callback = function(ev)
      local name, kind = ev.data.spec.name, ev.data.kind
      if name == "markdoc-language-server" and (kind == "install" or kind == "update") then
        vim.notify("Building markdoc-language-server...")
        local build = "npm ci && (cd server && npm ci) && (cd client && npm ci) && npm run build"
        vim.system({ "sh", "-c", build }, { cwd = ev.data.path }, function(result)
          vim.schedule(function()
            if result.code == 0 then
              vim.notify("Built markdoc-language-server; reopen Markdoc files to attach")
            else
              vim.notify("markdoc-language-server build failed:\n" .. result.stderr, vim.log.levels.ERROR)
            end
          end)
        end)
      end
    end,
  })
  vim.pack.add({ "https://github.com/jil-stripe/markdoc-language-server" }, { confirm = false })

  vim.lsp.config("markdoc_ls", {
    cmd = { "node", vim.pack.get({ "markdoc-language-server" })[1].path .. "/dist/server/wrapper.js", "--stdio" },
    filetypes = { "markdown", "markdoc" },
  })
end

return M
