-- `gb` in visual mode (mapped in init.lua): wrap the selection into a comment
-- reflowed to 'textwidth', or unwrap an existing /* ... */ block comment.
local M = {}

-- wrap `text` into a comment, reflowed to 'textwidth'. For block-style
-- commentstrings (e.g. "/* %s */") this produces a /* ... */ block with
-- " * " continuation lines; otherwise each wrapped line is prefixed with
-- the line-comment leader (e.g. "// ")
local function format_as_comment(text)
  local textwidth = vim.bo.textwidth > 0 and vim.bo.textwidth or 79
  local cs = vim.bo.commentstring
  local left, right = cs:match("^(.-)%%s(.*)$")
  left, right = vim.trim(left or "/*"), vim.trim(right or "*/")

  local function wrap(words_text, width)
    local out = {}
    for word in words_text:gmatch("%S+") do
      if #out == 0 or #out[#out] + 1 + #word > width then
        table.insert(out, word)
      else
        out[#out] = out[#out] .. " " .. word
      end
    end
    return out
  end

  if right == "" then
    local prefix = left .. " "
    local out = {}
    for _, w in ipairs(wrap(text, textwidth - #prefix)) do
      table.insert(out, prefix .. w)
    end
    return out
  end

  if #text + #left + #right + 2 <= textwidth then
    return { left .. " " .. text .. " " .. right }
  end

  local out = {}
  for i, w in ipairs(wrap(text, textwidth - 3)) do
    table.insert(out, (i == 1 and (left .. " ") or " * ") .. w)
  end
  table.insert(out, " " .. right)
  return out
end

-- gb on a selection: if it's a /* ... */ block comment, strip the wrapper and
-- the leading "* " continuation markers; otherwise wrap the selected text
-- into a new comment (reflowed to 'textwidth')
function M.toggle()
  -- read the live selection: '< and '> only update after leaving visual mode,
  -- so inside this mapping they still point at the previous selection
  local start_line, end_line = vim.fn.line("v"), vim.fn.line(".")
  if start_line > end_line then
    start_line, end_line = end_line, start_line
  end
  vim.cmd("normal! \27") -- back to normal mode
  local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)

  local first = vim.trim(lines[1])
  local last = vim.trim(lines[#lines])
  if not (first:match("^/%*") and last:match("%*+/$")) then
    local text = table.concat(
      vim.tbl_map(function(l)
        return vim.trim(l)
      end, lines),
      " "
    )
    vim.api.nvim_buf_set_lines(0, start_line - 1, end_line, false, format_as_comment(text))
    return
  end

  lines[1] = lines[1]:gsub("^(%s*)/%*%s?", "%1")
  lines[#lines] = lines[#lines]:gsub("%s*%*+/%s*$", "")
  for i, line in ipairs(lines) do
    lines[i] = line:gsub("^%s*%*%s?", "")
  end

  local result = {}
  for i, line in ipairs(lines) do
    if not ((i == 1 or i == #lines) and #lines > 1 and line:match("^%s*$")) then
      table.insert(result, line)
    end
  end

  vim.api.nvim_buf_set_lines(0, start_line - 1, end_line, false, result)
end

return M
