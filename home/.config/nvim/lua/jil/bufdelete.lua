-- ,bd and ,bo (mapped in init.lua).
--
-- delete(): delete the current buffer without closing its window. Every window showing it
-- switches to the most recently used file buffer first, so splits (like a
-- fugitive pane) keep their layout. Special buffers (fugitive, help, quickfix,
-- terminals) are deleted with plain :bdelete, which closes their window.
local M = {}

local function is_file_buf(buf)
  return vim.bo[buf].buflisted and vim.bo[buf].buftype == ""
end

function M.delete()
  local buf = vim.api.nvim_get_current_buf()
  if not is_file_buf(buf) then
    vim.cmd.bdelete()
    return
  end
  if vim.bo[buf].modified then
    vim.notify("No write since last change (add ! to override)", vim.log.levels.ERROR)
    return
  end

  local target, last_used = nil, -1
  for _, info in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
    if info.bufnr ~= buf and is_file_buf(info.bufnr) and info.lastused > last_used then
      target, last_used = info.bufnr, info.lastused
    end
  end
  target = target or vim.api.nvim_create_buf(true, false)

  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    vim.api.nvim_win_set_buf(win, target)
  end
  vim.cmd.bdelete(buf)
end

-- Delete every other listed buffer that has no unsaved changes.
function M.delete_others()
  local current = vim.api.nvim_get_current_buf()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if buf ~= current and vim.bo[buf].buflisted and not vim.bo[buf].modified then
      vim.api.nvim_buf_delete(buf, {})
    end
  end
end

return M
