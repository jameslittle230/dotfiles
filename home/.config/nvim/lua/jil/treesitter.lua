-- Start Tree-sitter for every buffer whose filetype has a parser, installing
-- the parser first if needed, and keep parsers up to date. Called from
-- init.lua after nvim-treesitter is added.
local M = {}

local function attach(buf, language)
  if not vim.api.nvim_buf_is_valid(buf) or not vim.treesitter.language.add(language) then
    return false
  end
  vim.treesitter.start(buf, language)
  vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  return true
end

-- Stop a highlighter left over from the buffer's previous filetype (e.g. after
-- :set ft=text in an HTML buffer), so it falls back to regex highlighting.
local function detach(buf)
  if vim.treesitter.highlighter.active[buf] then
    vim.treesitter.stop(buf)
  end
end

-- `preinstall`: parsers to install up front. The FileType autocmd installs a
-- buffer's own parser on demand, but parsers that only appear as injections
-- (e.g. code fences in docs) never trigger it. install() skips parsers that are
-- already installed.
function M.setup(preinstall)
  local ts = require("nvim-treesitter")
  local available = ts.get_available()
  ts.install(preinstall)

  local group = vim.api.nvim_create_augroup("jil.treesitter", { clear = true })

  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    callback = function(args)
      local buf = args.buf
      local language = vim.treesitter.language.get_lang(args.match)
      if not language then
        return detach(buf)
      end

      if vim.tbl_contains(ts.get_installed("parsers"), language) then
        attach(buf, language)
      elseif vim.tbl_contains(available, language) then
        ts.install(language):await(function()
          -- skip if the filetype changed again while the parser installed
          if vim.api.nvim_buf_is_valid(buf) and vim.treesitter.language.get_lang(vim.bo[buf].filetype) == language then
            attach(buf, language)
          end
        end)
      elseif not attach(buf, language) then
        detach(buf)
      end
    end,
  })

  -- nvim-treesitter's parsers must be rebuilt to match its queries after it updates.
  vim.api.nvim_create_autocmd("PackChanged", {
    group = group,
    callback = function(ev)
      if ev.data.spec.name == "nvim-treesitter" and ev.data.kind == "update" then
        if not ev.data.active then
          vim.cmd.packadd("nvim-treesitter")
        end
        vim.cmd("TSUpdate")
      end
    end,
  })
end

return M
