# Code review in the terminal

A workflow for reviewing branches and pull requests without leaving the
terminal. Everything here is already installed by `brew bundle` and the Neovim
config, and `,` is the leader key.

## The tools and what each is for

| Tool | Use it for |
|------|------------|
| `gh` | Finding PRs, checking them out, reading the description, submitting the review |
| diffview.nvim | The main review screen: side-by-side diffs of a whole branch, or one commit at a time |
| gitsigns | Blame and hunk navigation inside normal buffers |
| fugitive | Full-file blame (`:Git blame`) and any other git command from inside Neovim |
| delta | Side-by-side diffs from the shell (`git diff`, `git show`, `git log -p`) |
| lazygit | Quick visual browsing of branches and commits, and comparing any two of them |
| fzf-lua | Switching branches (`,go`) |

## Neovim keys

### Opening a review

| Key / command | What it opens |
|---------------|---------------|
| `,gv` / `:Review` | Everything the current branch changes since it left `origin/main` (or `origin/master`), one file at a time |
| `,gc` / `:ReviewCommits` | The branch's commits, oldest first; pick one to see only its changes |
| `:Review <base>` | The same, against another base, e.g. `:Review release-2.3` |
| `:Review <base> <branch>` | A branch you haven't checked out, e.g. `:Review origin/main origin/fix-login`. Also works with `:ReviewCommits` |
| `,gw` | Your own uncommitted changes, so you can review them before you commit |
| `,gh` | History of the current file. In visual mode: history of just the selected lines |
| `,go` | Pick a branch and switch to it |
| `,gf` | Fuzzy-find among the files the branch changes. `ctrl-q` sends the marked files to the quickfix list |
| `,gM` | Toggle the git signs, and `]g` / `[g`, between uncommitted changes and everything the branch changes |

Arguments to `:Review` and `:ReviewCommits` tab-complete branch names.

`:Review` compares against the *merge base* (`base...HEAD`), so changes that
landed on main after the branch was cut don't show up. It uses `origin/main`
rather than your local `main`, so a stale local main can't add unrelated
commits. Run `git fetch` first to get up-to-date refs.

### Inside a review

Diffview opens in its own tab, with a file list on the left and the old and new
versions side by side.

| Key | Action |
|-----|--------|
| `<Tab>` / `<S-Tab>` | Next / previous file. In `:ReviewCommits` this walks into the next commit when a commit's files run out, so you can tab through a whole branch |
| `]c` / `[c` | Next / previous change within the file |
| `j` / `k`, `<CR>` | Move through the file list or the commit list, and open the selected entry |
| `,e` | Jump to the file list |
| `,b` | Hide or show the file list, for more room |
| `i` | Switch the file list between a flat list and a tree |
| `zR` / `zM` | Expand / collapse unchanged regions (`zo` / `zc` for one region) |
| `L` | Show the full commit message and stats (in `:ReviewCommits`) |
| `y` | Copy the selected commit's hash |
| `gf` | Open the file in a normal buffer in your previous tab |
| `g<C-x>` | Switch to an over-and-under layout |
| `g?` | List every key |
| `q` | Close the review |

With `:Review` (no branch argument), the right side is the actual file on disk.
That means LSP works: `gd`, `grr` (references), `K` (hover) and diagnostics all
work while you read, and you can fix things as you go.

### Digging into context

| Key / command | Use it to answer |
|---------------|------------------|
| `,gb` / `,gB` | Who changed this line, and in which commit (`,gB` shows the full message) |
| `,gt` | Show blame at the end of the current line as you move around |
| `:Git blame` | Blame for the whole file in a side panel. `<CR>` on a line opens that commit; `~` re-blames from the commit before |
| visual `,gh` | How did these lines get to be like this? |
| `,sg` | Where else is this pattern used? |

## The review, step by step

### 1. Get the code

For a GitHub PR:

```sh
gh pr list                   # or: gh pr status
gh pr checkout 123           # checks out the PR's branch, even from a fork
```

For any other branch: `git fetch`, then `,go` in Neovim (or `git switch <branch>`).

If you're in the middle of your own work and don't want to stash, review in a
separate worktree:

```sh
git fetch
git worktree add ../myrepo-review origin/feature-branch
cd ../myrepo-review && nvim
# when done:
git worktree remove ../myrepo-review
```

Or skip checking out entirely with `:Review origin/main origin/feature-branch`.
You lose LSP on the new side, but nothing on disk changes.

### 2. Get oriented before reading code

```sh
gh pr view 123                      # description, linked issues, checks
gh pr checks 123                    # is CI green?
git log --oneline origin/main..     # the commits, newest first
git diff --stat origin/main...      # which files changed, and how much
```

Read the description first and work out what the change is *supposed* to do.
Then decide how to read it:

- **Commits tell a story** (each one a self-contained step): read commit by
  commit with `,gc`. Each diff is small and has its own explanation.
- **Commits are noise** ("wip", "fix", "address comments"): read the whole
  branch at once with `,gv`.

### 3. First pass: the shape of the change

Open `,gv` and skim the file list with `<Tab>`, without reading line by line.
Look for:

- Where the core of the change is, versus the plumbing around it
- Tests: are there any, and do they cover what the description promises?
- Anything surprising: files that shouldn't need to change, big deletions,
  generated files, new dependencies

A good reading order is often: tests first (they say what the code should do),
then the core logic, then the callers and plumbing.

### 4. Second pass: line by line

Go file by file (`<Tab>`) and change by change (`]c`). For each change, ask:

- **Correctness:** does it do what it claims? Off-by-one errors, nil or empty
  inputs, error paths, concurrency, a missing `await`?
- **Callers:** use `grr` on changed functions. Did their behaviour change for
  code that isn't in the diff?
- **History:** if a line looks wrong but deliberate, `,gb` it. There may be a
  reason it was that way.
- **Tests:** would they fail if the change were broken?
- **Clarity:** will someone understand it in six months? Names, comments,
  structure.
- **Security and data:** user input, auth checks, secrets, migrations, anything
  irreversible.

Keep notes as you go (see step 6), with the file and line for each.

### 5. Run it

With the branch checked out, run the tests and try the feature. Reading finds
most problems, but running finds the ones that look fine on screen.

### 6. Leave feedback

Collect comments in a scratch buffer while reviewing, e.g. `:e /tmp/review-123.md`.
Label each one so the author knows what matters:

- **blocking:** must change before merging
- **question:** I don't understand this; it might be fine
- **nit:** take it or leave it

Then submit from the terminal:

```sh
gh pr review 123 --comment -F /tmp/review-123.md
gh pr review 123 --request-changes -F /tmp/review-123.md
gh pr review 123 --approve -b "Looks good"
```

`gh` can't leave comments on specific lines. For those, `gh pr view 123 --web`
opens the PR in the browser, where you can paste the notes onto the right
lines.

### 7. Re-review after the author pushes changes

You only want to see what changed since your last review.

If they added commits on top, check out the new version and open
`:ReviewCommits <last-commit-you-reviewed>`, or `:Review <that-commit>`, to see
just the new work. `y` in the commit list copies a hash, so note the last one
you reviewed.

If they rebased or force-pushed, compare the old and new versions of the branch
commit by commit:

```sh
gh pr checkout 123                                   # moves your branch to the new version
git range-diff origin/main feature@{1} feature       # old version vs new
```

`feature@{1}` is where your local branch pointed before the checkout updated it.

## From the shell, without Neovim

delta is git's pager, configured side by side, so these are all quick looks:

```sh
git diff origin/main...              # whole branch (n / N jump between files)
git log -p --reverse origin/main..   # commit by commit, oldest first
git show <sha>                       # one commit
git lines                            # recent commits (alias in .gitconfig)
```

In lazygit, the branches and commits panels are a fast way to look around:
`<Enter>` on a commit lists its files, and `<Enter>` on a file shows its diff.
To compare any two refs, select one, press `W` and choose to diff against it,
then move to the other; press `W` again to leave diff mode.

## Habits that make reviews better

- **Review in passes.** Shape first, then details. Mixing them means you nitpick
  names in code that shouldn't exist.
- **Time-box it.** Attention drops after about an hour. Split big PRs, or ask
  the author to.
- **Read the tests as a spec.** If you can't tell what the code should do from
  the tests, that's a comment.
- **Comment on the code, not the author**, and say why: "this breaks when
  `items` is empty, because..." beats "this is wrong".
- **Approve with nits.** If the only remaining comments are nits, approve and
  trust the author to handle them.
- **Review your own branch first.** Run `,gv` before opening a PR and you'll
  catch the debug prints and stray files yourself.
