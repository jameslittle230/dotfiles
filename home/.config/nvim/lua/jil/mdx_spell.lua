local M = {}

-- Byte ranges ([start, end), 1-based) of MDX's JavaScript syntax: import/export
-- blocks, JSX tags with their props, and {expressions}. Code spans and fences are
-- skipped so their braces and angle brackets aren't mistaken for JSX.
local function mdx_code_ranges(text)
  local ranges = {}
  -- index just past the "}" matching the "{" at i, or nil if it's unclosed
  local function skip_braces(i)
    local depth = 0
    for j = i, #text do
      local c = text:sub(j, j)
      if c == "{" then
        depth = depth + 1
      elseif c == "}" then
        depth = depth - 1
        if depth == 0 then
          return j + 1
        end
      end
    end
  end
  -- index just past the ">" closing the tag that opens at i, or nil if it's unclosed
  local function skip_tag(i)
    local j = i + 1
    while j <= #text do
      local c = text:sub(j, j)
      if c == ">" then
        return j + 1
      elseif c == "{" then
        j = skip_braces(j)
        if not j then
          return nil
        end
      elseif c == '"' or c == "'" then
        j = text:find(c, j + 1, true)
        if not j then
          return nil
        end
        j = j + 1
      else
        j = j + 1
      end
    end
  end

  local i = 1
  while i <= #text do
    local c = text:sub(i, i)
    local at_line_start = i == 1 or text:sub(i - 1, i - 1) == "\n"
    local stop
    if at_line_start and (text:find("^import%s", i) or text:find("^export%s", i)) then
      local blank = text:find("\n%s*\n", i)
      stop = blank or #text + 1
    elseif c == "`" then
      -- jump past the matching backtick run (covers both code spans and fences)
      local run = text:match("^`+", i)
      local close = text:find(run, i + #run, true)
      i = close and close + #run or i + #run
    elseif c == "{" then
      stop = skip_braces(i)
    elseif c == "<" and text:find("^[%a/>]", i + 1) then
      stop = skip_tag(i)
    end
    if stop then
      table.insert(ranges, { i, stop })
      i = stop
    elseif c ~= "`" then
      i = i + 1
    end
  end
  return ranges
end

-- Markdoc's grammar doesn't understand MDX, so mask its JavaScript from the spell
-- checker with extmarks (`spell = false` overrides treesitter's @spell).
local mdx_spell_ns = vim.api.nvim_create_namespace("mdx_nospell")
local function mdx_mask_spell(buf)
  vim.api.nvim_buf_clear_namespace(buf, mdx_spell_ns, 0, -1)
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local line_starts, offset = {}, 1
  for row, line in ipairs(lines) do
    line_starts[row] = offset
    offset = offset + #line + 1
  end
  local row = 1
  -- 1-based byte offset into the joined lines -> 0-based row, col
  local function to_pos(off)
    while row < #line_starts and line_starts[row + 1] <= off do
      row = row + 1
    end
    return row - 1, off - line_starts[row]
  end
  for _, range in ipairs(mdx_code_ranges(table.concat(lines, "\n"))) do
    local start_row, start_col = to_pos(range[1])
    local end_row, end_col = to_pos(range[2])
    vim.api.nvim_buf_set_extmark(buf, mdx_spell_ns, start_row, start_col, {
      end_row = end_row,
      end_col = end_col,
      spell = false,
    })
  end
end

-- mask now and again after every change in this buffer
function M.attach(buf)
  mdx_mask_spell(buf)
  vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
    buffer = buf,
    group = vim.api.nvim_create_augroup("mdx_nospell_" .. buf, {}),
    callback = function()
      mdx_mask_spell(buf)
    end,
  })
end

return M
