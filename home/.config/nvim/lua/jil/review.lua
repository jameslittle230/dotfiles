-- Branch review helpers on top of diffview.nvim. The workflow they support is
-- described in docs/code-review.md in the dotfiles repo.
local M = {}

local function git(args)
  local out = vim.system(vim.list_extend({ "git" }, args), { text = true }):wait()
  return out.code == 0 and vim.trim(out.stdout) or nil
end

-- The branch to review against: origin's default branch (origin/main or
-- origin/master), else a local main/master. The remote ref is preferred so a
-- stale local main doesn't add unrelated commits to the review.
function M.default_base()
  local head = git({ "symbolic-ref", "--short", "refs/remotes/origin/HEAD" })
  if head then
    return head
  end
  for _, ref in ipairs({ "origin/main", "origin/master", "main", "master" }) do
    if git({ "rev-parse", "--verify", "--quiet", ref }) then
      return ref
    end
  end
  return "HEAD~1"
end

-- Everything the branch changes since it diverged from base, one side-by-side
-- diff per file. With no head, HEAD is used and the right side is the real file
-- on disk, so LSP, gd and edits work while reviewing.
function M.open(base, head)
  base = base or M.default_base()
  if head then
    vim.cmd(("DiffviewOpen %s...%s"):format(base, head))
  else
    vim.cmd(("DiffviewOpen %s...HEAD --imply-local"):format(base))
  end
end

-- The branch's commits, oldest first; select one to see just its changes.
function M.commits(base, head)
  base = base or M.default_base()
  vim.cmd(("DiffviewFileHistory --range=%s..%s --reverse"):format(base, head or "HEAD"))
end

-- The commit where the current branch left base (default: origin's main
-- branch), or nil with a warning if there is none.
function M.merge_base(base)
  local commit = git({ "merge-base", base or M.default_base(), "HEAD" })
  if not commit then
    vim.notify("No merge base to compare against", vim.log.levels.WARN)
  end
  return commit
end

-- Files the branch changes since it left base, in the fzf-lua picker.
function M.find_changed_files()
  local base = M.merge_base()
  if base then
    require("fzf-lua").git_diff({ ref = base })
  end
end

-- Switch gitsigns (signs, ]g and [g, ,gp) between showing uncommitted changes
-- and everything the branch changes since it left the default branch.
local signs_on_branch = false
function M.toggle_signs()
  local base
  if not signs_on_branch then
    base = M.merge_base()
    if not base then
      return
    end
  end
  signs_on_branch = not signs_on_branch
  require("gitsigns").change_base(base, true)
  vim.notify(signs_on_branch and "Git signs: whole branch" or "Git signs: uncommitted")
end

-- Completion for branch/ref arguments.
function M.complete_refs(arglead)
  local refs = git({ "for-each-ref", "--format=%(refname:lstrip=2)", "refs/heads", "refs/remotes" }) or ""
  return vim.tbl_filter(function(ref)
    return vim.startswith(ref, arglead) and not vim.endswith(ref, "/HEAD")
  end, vim.split(refs, "\n", { trimempty = true }))
end

return M
