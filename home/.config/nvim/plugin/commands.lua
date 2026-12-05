-- Standalone user commands. Neovim sources plugin/*.lua automatically after
-- init.lua; keymaps for these stay in init.lua.

local startup_dir = require("jil.startup").dir

-- copy the current file's path relative to the startup directory, else the
-- git root, else home, else /
vim.api.nvim_create_user_command("CPPath", function()
  local name = vim.api.nvim_buf_get_name(0)
  if name == "" then
    vim.notify("CPPath: buffer has no file", vim.log.levels.WARN)
    return
  end
  local path = vim.fs.normalize(vim.fn.fnamemodify(name, ":p"))
  local rel = (startup_dir and vim.fs.relpath(startup_dir, path))
    or (vim.fs.root(path, ".git") and vim.fs.relpath(vim.fs.root(path, ".git"), path))
    or vim.fs.relpath(vim.fs.normalize("~"), path)
    or vim.fs.relpath("/", path)
  vim.fn.setreg("+", rel)
  vim.api.nvim_echo({ { rel } }, false, {})
end, { desc = "Copy relative file path to clipboard" })

vim.api.nvim_create_user_command("FormatDisable", function(args)
  if args.bang then
    -- FormatDisable! will disable formatting just for this buffer
    vim.b.disable_autoformat = true
  else
    vim.g.disable_autoformat = true
  end
end, {
  desc = "Disable autoformat-on-save",
  bang = true,
})

vim.api.nvim_create_user_command("FormatEnable", function()
  vim.b.disable_autoformat = false
  vim.g.disable_autoformat = false
end, {
  desc = "Re-enable autoformat-on-save",
})

-- vim.pack never deletes plugins on its own. Run this after removing a plugin
-- from the vim.pack.add() calls: it deletes every installed plugin that this
-- session didn't add, after asking.
vim.api.nvim_create_user_command("PackClean", function()
  local unused = vim.iter(vim.pack.get())
    :filter(function(p)
      return not p.active
    end)
    :map(function(p)
      return p.spec.name
    end)
    :totable()
  if #unused == 0 then
    vim.notify("PackClean: no unused plugins")
    return
  end
  local prompt = "Delete " .. #unused .. " unused plugin(s)?\n" .. table.concat(unused, "\n")
  if vim.fn.confirm(prompt, "&Yes\n&No", 2) == 1 then
    vim.pack.del(unused)
    vim.notify("PackClean: deleted " .. table.concat(unused, ", "))
  end
end, { desc = "Delete installed plugins that init.lua no longer adds" })

-- :Review [base] [head] diffs a branch against where it left base (default:
-- origin's main branch); :ReviewCommits [base] [head] walks its commits.
for name, fn in pairs({ Review = "open", ReviewCommits = "commits" }) do
  vim.api.nvim_create_user_command(name, function(args)
    require("jil.review")[fn](args.fargs[1], args.fargs[2])
  end, {
    nargs = "*",
    complete = function(arglead)
      return require("jil.review").complete_refs(arglead)
    end,
    desc = fn == "open" and "Review branch changes in diffview" or "Review branch commit by commit",
  })
end
