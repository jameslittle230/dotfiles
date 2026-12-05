-- The directory passed on the command line (e.g. `nvim .`), if any.
-- Used by init.lua (open the file picker there) and :CPPath.
local M = {}

M.dir = vim.fn.argc() > 0
    and vim.fn.isdirectory(vim.fn.argv(0)) == 1
    and vim.fs.normalize(vim.fn.fnamemodify(vim.fn.argv(0), ":p"))
  or nil

return M
