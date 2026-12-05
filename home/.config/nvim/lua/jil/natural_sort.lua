-- Sort mini.files entries: directories first, then names in natural order,
-- comparing runs of digits as numbers, so "2-foo" sorts before "10-bar".
local function key(name)
  return (name:lower():gsub("%d+", function(d)
    return string.format("%012d", tonumber(d))
  end))
end

return function(entries)
  table.sort(entries, function(a, b)
    local a_dir, b_dir = a.fs_type == "directory", b.fs_type == "directory"
    if a_dir ~= b_dir then
      return a_dir
    end
    return key(a.name) < key(b.name)
  end)
  return entries
end
