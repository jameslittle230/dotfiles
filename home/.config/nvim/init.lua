-- Config layers: this file is shared, lua/platform.lua (tracked) holds settings
-- for this kind of machine, and lua/local.lua (gitignored, optional) holds
-- per-machine overrides.
--
-- This file holds options, keymaps and plugin setup, in load order. Larger
-- pieces of custom logic live in lua/jil/*.lua, and standalone user commands
-- in plugin/commands.lua (loaded automatically after this file).
local platform = require("platform")

vim.g.mapleader = "," -- set leader key to comma
vim.g.maplocalleader = "," -- set local leader key to comma

vim.g.loaded_netrw = 1 -- keep the legacy netrw file explorer from loading
vim.g.loaded_netrwPlugin = 1
vim.o.breakindent = true -- wrapped lines continue visually indented
vim.o.clipboard = "unnamedplus" -- use system clipboard for yank/paste
vim.o.expandtab = true -- insert spaces instead of tabs
vim.o.ignorecase = true -- ignore case when searching
vim.o.inccommand = "split" -- preview substitutions live in a split
vim.o.list = true -- show invisible characters
vim.o.listchars = { tab = "  ", trail = "·", nbsp = "␣" } -- symbols for invisible characters
vim.o.mouse = "a" -- enable mouse support in all modes
vim.o.number = true -- show absolute line numbers
vim.o.relativenumber = true -- show relative line numbers
vim.o.scrolloff = 8 -- keep 8 lines visible above/below cursor
vim.o.shiftwidth = 2 -- spaces to use for each indent step
vim.o.showmode = false -- don't show mode (e.g. -- INSERT --) in command line
vim.o.signcolumn = "yes" -- always show the sign column (prevents layout shift)
vim.o.smartcase = true -- case-sensitive search if pattern has uppercase
vim.o.splitbelow = true -- new horizontal splits open below
vim.o.splitright = true -- new vertical splits open to the right
vim.o.tabstop = 2 -- number of spaces a tab character counts for
vim.o.textwidth = 80 -- wrap text at 80 characters
vim.o.colorcolumn = "+1" -- visual guide at textwidth+1
vim.o.undofile = true -- persist undo history across sessions
vim.o.winborder = "rounded"
vim.o.foldcolumn = "1" -- show fold indicators in a column left of the numbers
vim.o.foldlevel = 99 -- open all folds by default
vim.o.foldlevelstart = 99 -- open all folds when opening a file
-- folds come from Tree-sitter (no folds without a parser); the LspAttach
-- autocmd switches to the language server's folds where it has them
vim.o.foldmethod = "expr"
vim.o.foldexpr = vim.treesitter.foldexpr
vim.o.foldtext = "" -- show the fold's first line, syntax highlighted
vim.o.fillchars = { eob = " ", fold = " ", foldopen = "", foldsep = " ", foldinner = " ", foldclose = "" }

-- optional plugins that ship with Neovim
vim.cmd("packadd nvim.difftool")
vim.cmd("packadd nvim.undotree")

-- All of this file's autocmds are in one group, cleared first, so sourcing it
-- again (:so) replaces them instead of adding duplicates.
local augroup = vim.api.nvim_create_augroup("jil", { clear = true })
local function autocmd(event, opts)
  vim.api.nvim_create_autocmd(event, vim.tbl_extend("error", { group = augroup }, opts))
end

-- opts may be a table or just a description string; mappings are always silent
local function map(mode, l, r, opts)
  if type(opts) == "string" then
    opts = { desc = opts }
  end
  vim.keymap.set(mode, l, r, vim.tbl_extend("keep", opts or {}, { silent = true }))
end

map("i", "jk", "<Esc>") -- exit insert mode with jk
map("v", "<", "<gv") -- stay in visual mode after dedenting
map("v", ">", ">gv") -- stay in visual mode after indenting
map("n", "j", "v:count == 0 ? 'gj' : 'j'", { expr = true }) -- move down by visual line (respects wrap), unless counted
map("n", "k", "v:count == 0 ? 'gk' : 'k'", { expr = true }) -- move up by visual line (respects wrap), unless counted

map("n", "<C-j>", "<C-w>j") -- move to split below
map("n", "<C-k>", "<C-w>k") -- move to split above
map("n", "<C-h>", "<C-w>h") -- move to split left
map("n", "<C-l>", "<C-w>l") -- move to split right

map("n", "[p", '<Cmd>exe "put! " . v:register<CR>', "Paste Above")
map("n", "]p", '<Cmd>exe "put "  . v:register<CR>', "Paste Below")
map("x", "p", "P", { desc = "Paste without yanking" })

map("n", "D", '"_D', { desc = "Delete to end of line without yanking" })
map("n", "X", '"_X', { desc = "Delete char before cursor without yanking" })
map("n", "C", '"_C', { desc = "Change to end of line without yanking" })

map("n", ",wv", "<Cmd>vsplit<CR>", "Split vertical")
map("n", ",wh", "<Cmd>split<CR>", "Split horizontal")
map("n", ",w=", "<C-w>=", { desc = "Equal width" })
map("n", ",wc", "<C-w>c", "Close split")

map("n", ",bd", function()
  require("jil.bufdelete").delete()
end, "Delete buffer (keep window)")

map("n", ",bo", function()
  require("jil.bufdelete").delete_others()
end, "Delete other buffers")

-- <C-l> moves between splits (above), so <Esc> also does the part of the
-- default CTRL-L that matters: clearing multicursors (placed with Q, zq)
map("n", "<Esc>", function()
  vim.cmd.nohlsearch()
  vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace("nvim.multicursor"), 0, -1)
end, "Clear search highlight and multicursors")

local startup_dir = require("jil.startup").dir

-- personal nightfox fork: use the local checkout when present (for live color
-- tweaking; run :NightfoxCompile after edits), otherwise fetch it from GitHub
local jil_nightfox = vim.fn.expand("~/Code/jil-nightfox")
if vim.fn.isdirectory(jil_nightfox) == 1 then
  vim.opt.rtp:prepend(jil_nightfox)
else
  vim.pack.add({ "https://github.com/jameslittle230/jil-nightfox" }, { confirm = false })
end
require("nightfox").setup({ options = { styles = { comments = "italic" } } })
vim.cmd.colorscheme("nightfox")

vim.pack.add({ "https://github.com/nvim-treesitter/nvim-treesitter" }, { confirm = false })

require("jil.markdoc").setup_treesitter()
require("jil.nunjucks").setup()

-- Starts Tree-sitter per buffer, installing parsers on demand. These are
-- preinstalled because they also appear as injections (e.g. code fences).
require("jil.treesitter").setup({
  "bash",
  "html",
  "json",
  "lua",
  "markdoc",
  "markdoc_inline",
  "markdown",
  "markdown_inline",
  "python",
  "yaml",
})

vim.pack.add({
  "https://github.com/nvim-treesitter/nvim-treesitter-textobjects",
  "https://github.com/nvim-treesitter/nvim-treesitter-context",
  "https://github.com/windwp/nvim-ts-autotag",
  "https://github.com/folke/ts-comments.nvim", -- per-language commentstrings for the builtin gc
}, { confirm = false })
require("nvim-treesitter-textobjects").setup({})
require("nvim-ts-autotag").setup()
require("ts-comments").setup()

-- gb on a selection: unwrap a /* ... */ block comment, or wrap the text into a
-- new comment reflowed to 'textwidth'
map("x", "gb", require("jil.comment_wrap").toggle, "Toggle block comment, wrapping/unwrapping to textwidth")

local ts_select = require("nvim-treesitter-textobjects.select")
local function tso(key, query, desc)
  map({ "x", "o" }, key, function()
    ts_select.select_textobject(query, "textobjects")
  end, desc)
end
tso("af", "@function.outer", "outer function")
tso("if", "@function.inner", "inner function")
-- keys chosen to leave the built-in ap/ip (paragraph) and ab/ib (parens) alone
tso("aa", "@parameter.outer", "outer parameter (argument)")
tso("ia", "@parameter.inner", "inner parameter (argument)")
tso("a=", "@assignment.outer", "outer assignment")
tso("i=", "@assignment.inner", "inner assignment")
tso("ao", "@block.outer", "outer block")
tso("io", "@block.inner", "inner block")
tso("ac", "@comment.outer", "outer comment")
tso("ic", "@comment.inner", "inner comment")

-- key/value text objects (ik/ak, iv/av, ie/ae): see lua/jil/entry_textobjects.lua
local select_entry_part = require("jil.entry_textobjects").select
for _, obj in ipairs({
  { "k", "key.outer", "key" },
  { "v", "value.outer", "value" },
  { "e", "entry.outer", "key/value entry" },
}) do
  map({ "x", "o" }, { "a" .. obj[1], "i" .. obj[1] }, function()
    select_entry_part(obj[2])
  end, obj[3])
end
require("treesitter-context").setup({ max_lines = 3, trim_scope = "outer" })

-- expand/shrink the visual selection by one syntax node: the built-in `an`/`in`
-- (treesitter, or LSP selection ranges without a parser), on Tab for repeated presses
map("x", "<Tab>", "an", { remap = true, desc = "Expand selection by one AST node" })
map("x", "<S-Tab>", "in", { remap = true, desc = "Shrink selection by one AST node" })

vim.pack.add({
  "https://github.com/saghen/blink.cmp",
  "https://github.com/saghen/blink.lib",
}, { confirm = false })

require("blink.cmp").setup({
  cmdline = { enabled = false },
  keymap = { preset = "enter" },
  fuzzy = { implementation = "lua" },
  completion = {
    keyword = { range = "full" },
    list = { selection = { preselect = false, auto_insert = true } },
    ghost_text = { enabled = true },
    menu = {
      draw = {
        columns = {
          { "kind_icon" },
          { "label", "label_description", gap = 1 },
          { "kind" },
        },
      },
    },
  },
})

vim.pack.add({
  "https://github.com/nvim-tree/nvim-web-devicons", -- icons (nerd font)
  "https://github.com/ibhagwan/fzf-lua", -- the fuzzy finder
}, { confirm = false })

require("fzf-lua").setup({
  winopts = {
    on_create = function()
      require("mini.files").close()
    end,
  },
  actions = {
    files = {
      true, -- keep the default file actions
      ["ctrl-q"] = require("fzf-lua.actions").file_sel_to_qf, -- send selected files to quickfix
      ["alt-q"] = false,
    },
  },
  files = { hidden = true },
  grep = {
    hidden = true,
    rg_opts = "--column --line-number --no-heading --color=always --smart-case --max-columns=4096 -g '!.git' -e",
  },
})
-- vim.ui.select() opens in fzf-lua: LSP code actions, and the built-in menus
-- that use it (z= spelling suggestions, :tselect, :recover, :browse oldfiles)
require("fzf-lua").register_ui_select()

map("n", ",s", "<Cmd>FzfLua builtin<CR>", "FzfLua")
map("n", ",sf", "<Cmd>FzfLua files<CR>", "Find files")
map("n", ",sg", "<Cmd>FzfLua live_grep<CR>", "Live grep")
map("n", ",sb", "<Cmd>FzfLua buffers<CR>", "Find buffers")
map("n", ",sr", "<Cmd>FzfLua resume<CR>", "Resume last search")
map("n", ",ss", "<Cmd>FzfLua lsp_document_symbols<CR>", "Document symbols")
map("n", ",sS", "<Cmd>FzfLua lsp_workspace_symbols<CR>", "Workspace symbols")

-- `nvim <dir>`: open the file picker in that directory instead of an empty
-- directory buffer
if startup_dir then
  autocmd("VimEnter", {
    once = true,
    callback = function()
      vim.schedule(function()
        require("fzf-lua").files({ cwd = startup_dir })
      end)
    end,
  })
end

vim.pack.add({ "https://github.com/nvim-lualine/lualine.nvim" }, { confirm = false })

-- The Tree-sitter parser highlighting the current buffer, or nil.
local function ts_lang()
  local hl = vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()]
  return hl and hl.tree:lang()
end

require("lualine").setup({
  options = {
    section_separators = "",
    component_separators = "",
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { { "branch", icons_enabled = false }, "diff", "diagnostics" },
    lualine_c = { { "filename", path = 1 } },
    lualine_x = {
      "lsp_status",
      -- Tree-sitter: 󰙅 when it highlights the buffer, plus the parser's name
      -- when that isn't the filetype (e.g. "󰙅 jinja" for njk). Warning colour
      -- if it's not the parser registered for the filetype (html in njk).
      {
        function()
          local lang = ts_lang()
          if not lang then
            return ""
          end
          return lang == vim.bo.filetype and "󰙅" or "󰙅 " .. lang
        end,
        color = function()
          local lang = ts_lang()
          if lang and lang ~= vim.treesitter.language.get_lang(vim.bo.filetype) then
            return "DiagnosticWarn"
          end
        end,
      },
      { "filetype", icons_enabled = false },
    },
    lualine_y = { "searchcount", "progress" },
    lualine_z = { "location" },
  },
})

vim.diagnostic.config({
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = " ",
      [vim.diagnostic.severity.WARN] = " ",
      [vim.diagnostic.severity.INFO] = " ",
      [vim.diagnostic.severity.HINT] = " ",
    },
  },
  virtual_text = true,
  virtual_lines = false,
})

map("n", ",dl", function()
  local vl = vim.diagnostic.config().virtual_lines ~= false
  vim.diagnostic.config({ virtual_lines = not vl, virtual_text = vl })
end, "Toggle LSP lines")

vim.pack.add({
  "https://github.com/j-hui/fidget.nvim", -- vim.notify messages
  "https://github.com/nvim-mini/mini.tabline",
  "https://github.com/nvim-mini/mini.splitjoin", -- gS
  "https://github.com/nvim-mini/mini.bracketed",
  "https://github.com/nvim-mini/mini.move",
  "https://github.com/windwp/nvim-autopairs",
  "https://github.com/kylechui/nvim-surround",
  "https://github.com/gregorias/nvim-surround-wk",
  "https://github.com/tpope/vim-fugitive",
  "https://github.com/folke/which-key.nvim",
  "https://github.com/akinsho/git-conflict.nvim",
}, { confirm = false })

-- keep non-file buffers (directory listings, quickfix) out of the tabline
autocmd("FileType", {
  pattern = "qf",
  callback = function(args)
    vim.bo[args.buf].buflisted = false
  end,
})
-- The directory browser lists its buffer when it renders (after FileType), and
-- :edit lists it again on every return, so unlist it after both
local function unlist_directory()
  if vim.bo.filetype == "directory" then
    vim.bo.buflisted = false
  end
end
autocmd("User", { pattern = "DirReadPost", callback = unlist_directory })
autocmd("BufEnter", { callback = unlist_directory })

require("mini.tabline").setup()
require("mini.splitjoin").setup()
-- no comment target: it would take over ]c/[c, which jump between diff changes
require("mini.bracketed").setup({ comment = { suffix = "" } })

-- ]]/[[ cycle buffers. Several ftplugins (markdown, python, rust, go, ...) map
-- them buffer-locally after FileType autocmds run, so set them per buffer once
-- the ftplugin is done
local function map_buffer_cycle(buf)
  map("n", "]]", function()
    require("mini.bracketed").buffer("forward")
  end, { buffer = buf, desc = "Next buffer" })
  map("n", "[[", function()
    require("mini.bracketed").buffer("backward")
  end, { buffer = buf, desc = "Previous buffer" })
end
map_buffer_cycle(0)
autocmd("FileType", {
  callback = function(args)
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(args.buf) then
        map_buffer_cycle(args.buf)
      end
    end)
  end,
})
require("mini.move").setup({
  mappings = {
    left = "<S-h>",
    right = "<S-l>",
    down = "<S-j>",
    up = "<S-k>",
  },
  options = {
    reindent_linewise = true,
  },
})
require("fidget").setup({
  -- LSP progress is off: lualine's lsp_status already shows it.
  progress = { poll_rate = false },
  notification = { override_vim_notify = true },
})
require("nvim-autopairs").setup({})
require("git-conflict").setup({})

require("which-key").setup({
  spec = {
    { ",s", group = "Search" },
    { ",w", group = "Window" },
    { ",b", group = "Buffer" },
    { ",g", group = "Git" },
    { ",l", group = "LSP" },
    { ",d", group = "Diagnostics" },
    { ",e", group = "Explorer" },
    { ",z", group = "vim.pack" },
  },
})

require("nvim-surround").setup({
  surrounds = {
    ["%"] = { -- e.g. ysiw% on "foo" -> {% foo %}
      add = { "{% ", " %}" },
      find = function()
        return require("nvim-surround.config").get_selection({ pattern = "{%%.-%%}" })
      end,
      delete = "^({%%%s-)().-(%s-%%})()$",
    },
    ["m"] = { -- e.g. ysiwm on "foo" -> {% tag %}foo{% /tag %}
      add = function()
        local config = require("nvim-surround.config")
        local tag = config.get_input("Markdoc tag: ")
        if not tag then
          return nil
        end
        return { { "{% " .. tag .. " %}" }, { "{% /" .. tag .. " %}" } }
      end,
      find = function()
        return require("nvim-surround.config").get_selection({ pattern = "{%%.-%%}.-{%%.-%%}" })
      end,
      delete = "^({%%.-%%})().-({%%.-%%})()$",
    },
    ["|"] = { -- e.g. ysiw| on "foo" -> |foo|
      add = { "|", "|" },
      find = function()
        return require("nvim-surround.config").get_selection({ pattern = "|.-|" })
      end,
      delete = "^(|)().-(|)()$",
    },
    ["L"] = { -- selection becomes the URL, e.g. Vy then SL -> [text](url)
      add = function()
        local config = require("nvim-surround.config")
        local text = config.get_input("Link text: ") or ""
        return { { "[" .. text .. "](" }, { ")" } }
      end,
      find = function()
        return require("nvim-surround.config").get_selection({ pattern = "%[.-%]%(.-%)" })
      end,
      delete = "^(%[.-%]%()().-(%))()$",
    },
    ["l"] = { -- selection becomes the link text, e.g. Vy then Sl -> [text](url)
      add = function()
        local config = require("nvim-surround.config")
        local url = config.get_input("URL: ") or ""
        return { { "[" }, { "](" .. url .. ")" } }
      end,
      find = function()
        return require("nvim-surround.config").get_selection({ pattern = "%[.-%]%(.-%)" })
      end,
      delete = "^(%[)().-(%]%(.-%))()$",
    },
  },
})
require("nvim-surround-wk").setup()

autocmd("FileType", {
  pattern = { "markdown", "markdoc" },
  callback = function(args)
    vim.opt_local.linebreak = true
    vim.opt_local.conceallevel = 2
    vim.opt_local.spell = true
    -- soft-wrap prose instead of hard-wrapping it while typing (`c` covers list
    -- items and blockquotes, which 'comments' treats as comment leaders). One
    -- flag per item: remove("tc") would look for a single flag named "tc"
    vim.opt_local.formatoptions:remove({ "t", "c" })

    -- keep MDX's JavaScript out of the spell checker
    if args.file:match("%.mdx$") then
      require("jil.mdx_spell").attach(args.buf)
    end
  end,
})

-- briefly highlight yanked and pasted text
autocmd({ "TextYankPost", "TextPutPost" }, {
  callback = function()
    vim.hl.hl_op()
  end,
})

-- continue the comment leader on <Enter> (e.g. aligns " * " in /* */ blocks),
-- using each filetype's `comments` option for the leader format
autocmd("FileType", {
  callback = function()
    vim.opt_local.formatoptions:append("r")
  end,
})

autocmd("LspAttach", {
  callback = function(args)
    -- let gq use Vim's built-in textwidth reflow instead of LSP range-formatting
    -- (conform.nvim + ,lf already handle LSP-based formatting)
    vim.bo[args.buf].formatexpr = ""

    -- use the server's folds instead of Tree-sitter's where it provides them
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client:supports_method("textDocument/foldingRange") then
      for _, win in ipairs(vim.fn.win_findbuf(args.buf)) do
        vim.wo[win][0].foldexpr = vim.lsp.foldexpr
      end
    end
  end,
})

vim.pack.add({ "https://github.com/nvim-mini/mini.files" }, { confirm = false })
require("mini.files").setup({
  content = { sort = require("jil.natural_sort") },
  options = { use_as_default_explorer = false },
})
map("n", ",ef", "<Cmd>lua MiniFiles.open(vim.api.nvim_buf_get_name(0))<CR>", "Open file picker")

vim.pack.add({ "https://github.com/lewis6991/gitsigns.nvim" }, { confirm = false })
require("gitsigns").setup({})
map("n", ",gs", "<Cmd>Gitsigns stage_hunk<CR>", "Stage hunk")
map("n", ",gr", "<Cmd>Gitsigns reset_hunk<CR>", "Reset hunk")
map("n", ",gS", "<Cmd>Gitsigns stage_buffer<CR>", "Stage buffer")
map("n", ",gR", "<Cmd>Gitsigns reset_buffer<CR>", "Reset buffer")
map("n", ",gb", "<Cmd>Gitsigns blame_line<CR>", "Blame line")
map("n", ",gp", "<Cmd>Gitsigns preview_hunk<CR>", "Preview hunk")
map("n", ",gd", "<Cmd>Gitsigns diffthis<CR>", "Diff this")
map("n", ",gB", "<Cmd>Gitsigns blame_line full=true<CR>", "Blame line full")
map("n", ",gt", "<Cmd>Gitsigns toggle_current_line_blame<CR>", "Toggle line blame")
map("n", ",gx", "<Cmd>Gitsigns preview_hunk_inline<CR>", "Toggle deleted")
map("n", "[g", "<Cmd>Gitsigns nav_hunk prev<CR>", "Previous hunk")
map("n", "]g", "<Cmd>Gitsigns nav_hunk next<CR>", "Next hunk")

-- Code review: side-by-side diffs of branches and commits, in their own tab.
-- :Review and :ReviewCommits (plugin/commands.lua) pick the base branch.
vim.pack.add({ "https://github.com/sindrets/diffview.nvim" }, { confirm = false })
local diffview_close = { "n", "q", "<Cmd>DiffviewClose<CR>", { desc = "Close diffview" } }
require("diffview").setup({
  enhanced_diff_hl = true, -- tell added, deleted and changed lines apart
  keymaps = {
    view = { diffview_close },
    file_panel = { diffview_close },
    file_history_panel = { diffview_close },
  },
})
map("n", ",gv", "<Cmd>Review<CR>", "Review branch vs main")
map("n", ",gc", "<Cmd>ReviewCommits<CR>", "Review branch commit by commit")
map("n", ",gh", "<Cmd>DiffviewFileHistory %<CR>", "File history")
map("x", ",gh", ":DiffviewFileHistory<CR>", "Line range history")
map("n", ",gw", "<Cmd>DiffviewOpen<CR>", "Review uncommitted changes")
map("n", ",go", "<Cmd>FzfLua git_branches<CR>", "Switch branch")
map("n", ",gf", function()
  require("jil.review").find_changed_files()
end, "Find files changed on branch")
map("n", ",gM", function()
  require("jil.review").toggle_signs()
end, "Toggle signs for whole branch")

vim.pack.add({ "https://github.com/stevearc/conform.nvim" }, { confirm = false })
local formatters_by_ft = {
  lua = { "stylua", lsp_format = "never" },
  python = { "black" },
  rust = { "rustfmt", lsp_format = "fallback" },
  ["_"] = { "trim_whitespace" },
}
-- prettierd when it's installed (much faster), else prettier
local prettier = { "prettierd", "prettier", stop_after_first = true }
for _, ft in ipairs({ "css", "html", "javascript", "javascriptreact", "markdown", "typescript", "typescriptreact" }) do
  formatters_by_ft[ft] = prettier
end
-- shell scripts are usually filetype sh, even with a bash shebang
local shfmt = { "shfmt", lsp_format = "fallback" }
formatters_by_ft.sh, formatters_by_ft.bash = shfmt, shfmt

require("conform").setup({
  formatters_by_ft = vim.tbl_extend("error", formatters_by_ft, platform.formatters_by_ft or {}),
  formatters = vim.tbl_extend("error", {
    stylua = {
      prepend_args = { "--indent-type", "Spaces", "--indent-width", "2", "--column-width", "120" },
    },
  }, platform.formatters or {}),
  format_on_save = function(bufnr)
    if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
      return
    end
    return { timeout_ms = 500 }
  end,
})

local lsp_servers = vim.tbl_extend("error", {
  lua_ls = {
    Lua = { workspace = { library = vim.api.nvim_get_runtime_file("lua", true) } },
  },
}, platform.lsp_servers or {})

vim.pack.add({
  "https://github.com/neovim/nvim-lspconfig", -- default configs for lsps
  "https://github.com/mason-org/mason.nvim", -- package manager
  "https://github.com/mason-org/mason-lspconfig.nvim", -- lspconfig bridge
  "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim", -- auto installer
}, { confirm = false })

require("mason").setup()
-- only start the servers listed above (plus any that platform.lua or local.lua
-- enables itself), not everything that happens to be installed in Mason
require("mason-lspconfig").setup({ automatic_enable = vim.tbl_keys(lsp_servers) })
require("mason-tool-installer").setup({
  ensure_installed = vim.tbl_keys(lsp_servers),
})

for server, config in pairs(lsp_servers) do
  vim.lsp.config(server, { settings = config })
end

-- Markdoc language server, built from my fork (configured, not enabled)
require("jil.markdoc").setup_lsp()

map("n", ",lf", function()
  local names = vim.tbl_map(function(f)
    return f.name
  end, require("conform").list_formatters(0))
  require("conform").format({ timeout_ms = 500 }, function(err, did_change)
    local suffix = #names > 0 and " (" .. table.concat(names, ", ") .. ")" or ""
    if err then
      vim.notify("Format error: " .. tostring(err), vim.log.levels.ERROR)
    elseif did_change then
      vim.notify("Formatted" .. suffix)
    else
      vim.notify("Already formatted" .. suffix)
    end
  end)
end, "Format file")
-- Lists open in fzf-lua (with preview), like the ,ss symbol searches.
map("n", ",lr", "<Cmd>FzfLua lsp_references<CR>", "References")
map("n", ",li", "<Cmd>FzfLua lsp_implementations<CR>", "Implementations")
map("n", ",lt", "<Cmd>FzfLua lsp_typedefs<CR>", "Type definition")
map("n", ",ln", vim.lsp.buf.rename, "Rename symbol")
map({ "n", "x" }, ",la", vim.lsp.buf.code_action, "Code actions")
map("n", ",dd", vim.diagnostic.open_float, "Show diagnostics")
-- Neovim's defaults remain too: K (hover), grr (references), gri
-- (implementation), grt (type definition), grn (rename), gra (code action)
-- jumps straight there when there's one definition, else lists them
map("n", "gd", "<Cmd>FzfLua lsp_definitions<CR>", "Go to definition")
map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")

map("n", ",zz", vim.pack.update, "Update plugins")
map("n", ",zc", "<Cmd>packdel ++all<CR>", "Delete unused plugins")

-- On startup, notify if ,zz or ,zc has anything to do.
require("jil.pack_status").setup()

if platform.setup then
  platform.setup()
end

-- Per-machine overrides (gitignored). Checked for explicitly so errors in it still surface.
if vim.uv.fs_stat(vim.fn.stdpath("config") .. "/lua/local.lua") then
  require("local")
end
