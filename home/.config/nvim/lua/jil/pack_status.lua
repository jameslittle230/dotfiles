-- On startup, say whether any plugins have updates (,zz) or are unused (,zc).
--
-- Unused plugins are found locally. For updates, each plugin's checked-out
-- revision is compared with the revision vim.pack.update() would move it to,
-- using the remote refs already on disk. At most once a day those refs are
-- refreshed first with a background `git fetch`. Everything runs
-- asynchronously, so startup isn't slowed down.
local M = {}

local fetch_interval = 24 * 60 * 60 -- seconds between background fetches
local stamp_path = vim.fn.stdpath("state") .. "/pack-status-fetched"

-- Names of installed plugins that this session didn't vim.pack.add(), which
-- ,zc (:packdel ++all) deletes.
function M.unused(plugins)
  return vim
    .iter(plugins or vim.pack.get(nil, { info = false }))
    :filter(function(p)
      return not p.active
    end)
    :map(function(p)
      return p.spec.name
    end)
    :totable()
end

-- Refs to try, in order, for the revision vim.pack.update() would check out.
-- vim.version() ranges are skipped: resolving them needs the tag list.
local function target_refs(p)
  local version = p.spec.version
  if version == nil then
    return { "origin/HEAD" } -- the default branch
  elseif type(version) == "string" then
    return { "origin/" .. version, version } -- a branch, else a tag or commit
  end
  return {}
end

-- Calls on_done(names) with the plugins whose target revision differs from
-- the checked-out one.
local function find_outdated(plugins, on_done)
  local outdated, pending = {}, #plugins
  local function finish()
    pending = pending - 1
    if pending == 0 then
      on_done(outdated)
    end
  end
  for _, p in ipairs(plugins) do
    local refs = target_refs(p)
    local function try(i)
      if not refs[i] then
        return finish()
      end
      local cmd = { "git", "rev-parse", "--verify", "--quiet", refs[i] .. "^{commit}" }
      vim.system(cmd, { cwd = p.path, text = true }, function(res)
        if res.code ~= 0 then
          return try(i + 1)
        end
        if vim.trim(res.stdout) ~= p.rev then
          table.insert(outdated, p.spec.name)
        end
        finish()
      end)
    end
    try(1)
  end
end

-- Fetches every plugin in parallel, then calls on_done. Failures (e.g. being
-- offline) are ignored: the comparison just uses the old refs.
local function fetch_all(plugins, on_done)
  local pending = #plugins
  for _, p in ipairs(plugins) do
    vim.system(
      { "git", "fetch", "--quiet", "--tags", "--force", "origin" },
      { cwd = p.path, env = { GIT_TERMINAL_PROMPT = "0" }, timeout = 60000 },
      function()
        pending = pending - 1
        if pending == 0 then
          local f = io.open(stamp_path, "w")
          if f then
            f:close()
          end
          on_done()
        end
      end
    )
  end
end

local function fetch_due()
  local stat = vim.uv.fs_stat(stamp_path)
  return not stat or os.time() - stat.mtime.sec > fetch_interval
end

function M.check()
  local all = vim.pack.get(nil, { info = false })
  local unused = M.unused(all)
  local plugins = vim
    .iter(all)
    :filter(function(p)
      return p.active
    end)
    :totable()
  if #plugins == 0 then
    return
  end

  local function report(outdated)
    local parts = {}
    if #outdated > 0 then
      table.sort(outdated)
      local names = #outdated <= 3 and " (" .. table.concat(outdated, ", ") .. ")" or ""
      table.insert(parts, ("%d plugin update(s)%s: run ,zz"):format(#outdated, names))
    end
    if #unused > 0 then
      -- named in full: ,zc (:packdel ++all) deletes them without asking
      table.sort(unused)
      table.insert(parts, ("%d unused plugin(s) (%s): run ,zc"):format(#unused, table.concat(unused, ", ")))
    end
    if #parts > 0 then
      vim.schedule(function()
        vim.notify(table.concat(parts, "; "))
      end)
    end
  end

  if fetch_due() then
    fetch_all(plugins, function()
      find_outdated(plugins, report)
    end)
  else
    find_outdated(plugins, report)
  end
end

-- Check once startup is done (after local.lua has added any plugins) and the
-- first screen is drawn, and only with a UI, so headless/scripted runs don't
-- fetch.
function M.setup()
  vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = function()
      if #vim.api.nvim_list_uis() > 0 then
        vim.defer_fn(M.check, 100)
      end
    end,
  })
end

return M
