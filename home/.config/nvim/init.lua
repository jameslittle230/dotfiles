-- Config layers: this file is shared, lua/platform.lua (tracked) holds settings
-- for this kind of machine, and lua/local.lua (gitignored, optional) holds
-- per-machine overrides.
local platform = require("platform")

vim.g.mapleader = "," -- set leader key to comma
vim.g.maplocalleader = "," -- set local leader key to comma

vim.g.loaded_netrw = 1 -- disable built-in file explorer netrw
vim.g.loaded_netrwPlugin = 1 -- disable netrw plugin
vim.o.breakindent = true -- wrapped lines continue visually indented
vim.o.clipboard = "unnamedplus" -- use system clipboard for yank/paste
vim.o.expandtab = true -- insert spaces instead of tabs
vim.o.ignorecase = true -- ignore case when searching
vim.o.inccommand = "split" -- preview substitutions live in a split
vim.o.list = true -- show invisible characters
vim.opt.listchars = { tab = "  ", trail = "·", nbsp = "␣" } -- symbols for invisible characters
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
vim.o.foldcolumn = "1" -- show fold indicators in the sign column
vim.o.foldlevel = 99 -- open all folds by default
vim.o.foldlevelstart = 99 -- open all folds when opening a file

-- optional plugins that ship with Neovim
vim.cmd("packadd nvim.difftool")
vim.cmd("packadd nvim.undotree")

local default_opts = { noremap = true, silent = true }
local function map(mode, l, r, opts)
  opts = opts or default_opts
  if type(opts) == "string" then
    opts = { desc = opts }
  end
  vim.keymap.set(mode, l, r, opts)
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

map("n", "<C-S-j>", "<cmd>resize +2<cr>", { desc = "Increase Window Height" })
map("n", "<C-S-k>", "<cmd>resize -2<cr>", { desc = "Decrease Window Height" })
map("n", "<C-S-h>", "<cmd>vertical resize -2<cr>", { desc = "Decrease Window Width" })
map("n", "<C-S-l>", "<cmd>vertical resize +2<cr>", { desc = "Increase Window Width" })

map("n", "[p", '<Cmd>exe "put! " . v:register<CR>', "Paste Above")
map("n", "]p", '<Cmd>exe "put "  . v:register<CR>', "Paste Below")
map("x", "p", "P", { desc = "Paste without yanking" })

map("n", "D", '"_D', { desc = "Delete to end of line without yanking" })
map("n", "X", '"_X', { desc = "Delete char before cursor without yanking" })
map("n", "C", '"_C', { desc = "Change to end of line without yanking" })

map("n", ",wv", ":vsplit<CR>", "Split vertical")
map("n", ",wh", ":split<CR>", "Split horizontal")
map("n", ",w=", "<C-w>=", { desc = "Equal width" })
map("n", ",wc", "<C-w>c", "Close split")

map("n", ",bd", "<Cmd>bd<CR>", "Delete buffer")
map("n", ",bo", function()
  local current = vim.api.nvim_get_current_buf()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if buf ~= current and vim.bo[buf].buflisted and not vim.bo[buf].modified then
      vim.api.nvim_buf_delete(buf, {})
    end
  end
end, "Delete other buffers")

map("n", "<Esc>", "<Cmd>noh<CR>", { desc = "Clear search highlight" })

-- directory passed on the command line (e.g. `nvim .`), if any
local startup_dir = vim.fn.argc() > 0
    and vim.fn.isdirectory(vim.fn.argv(0)) == 1
    and vim.fs.normalize(vim.fn.fnamemodify(vim.fn.argv(0), ":p"))
  or nil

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

-- nvim-treesitter reloads its parser registry on install/update.
vim.api.nvim_create_autocmd("User", {
  pattern = "TSUpdate",
  callback = function()
    local parsers = require("nvim-treesitter.parsers")
    for language, directory in pairs({
      markdoc = "tree-sitter-markdoc",
      markdoc_inline = "tree-sitter-markdoc-inline",
    }) do
      parsers[language] = {
        install_info = {
          url = "https://github.com/jil-stripe/treesitter-markdoc",
          revision = "ffb9468a5afed361e60ee04fbcf2bf15a1f46f83",
          location = directory,
          queries = directory .. "/queries",
        },
      }
    end
    parsers.markdoc.requires = { "markdoc_inline" }
  end,
})

-- Use Markdoc syntax for .md files while retaining Markdown filetype settings.
vim.treesitter.language.register("markdoc", "markdown")
vim.filetype.add({ extension = { markdoc = "markdoc", mdoc = "markdoc", mdx = "markdoc" } })

local function treesitter_try_attach(buf, language)
  if not vim.treesitter.language.add(language) then
    return
  end
  vim.treesitter.start(buf, language)
  vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
end

local available_parsers = require("nvim-treesitter").get_available()

-- the FileType autocmd below installs a buffer's own parser on demand; these
-- are preinstalled because they also appear as injections (e.g. code fences in
-- docs), which never trigger it. install() skips parsers already installed
require("nvim-treesitter").install({
  "bash",
  "json",
  "lua",
  "markdoc",
  "markdoc_inline",
  "markdown",
  "markdown_inline",
  "python",
  "yaml",
})

vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    local buf, filetype = args.buf, args.match
    local language = vim.treesitter.language.get_lang(filetype)
    if not language then
      return
    end

    local installed_parsers = require("nvim-treesitter").get_installed("parsers")

    if vim.tbl_contains(installed_parsers, language) then
      treesitter_try_attach(buf, language)
    elseif vim.tbl_contains(available_parsers, language) then
      require("nvim-treesitter").install(language):await(function()
        treesitter_try_attach(buf, language)
      end)
    else
      treesitter_try_attach(buf, language)
    end
  end,
})

vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == "nvim-treesitter" and kind == "update" then
      if not ev.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      vim.cmd("TSUpdate")
    end
  end,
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
local function smart_block_comment_toggle()
  local start_line = vim.fn.line("'<")
  local end_line = vim.fn.line("'>")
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
map("x", "gb", smart_block_comment_toggle, "Toggle block comment, wrapping/unwrapping to textwidth")

local ts_select = require("nvim-treesitter-textobjects.select")
local function tso(key, query, desc)
  map({ "x", "o" }, key, function()
    ts_select.select_textobject(query, "textobjects")
  end, desc)
end
tso("af", "@function.outer", "outer function")
tso("if", "@function.inner", "inner function")
tso("aa", "@assignment.outer", "outer assignment")
tso("ia", "@assignment.inner", "inner assignment")
tso("ab", "@block.outer", "outer block")
tso("ib", "@block.inner", "inner block")
tso("ac", "@comment.outer", "outer comment")
tso("ic", "@comment.inner", "inner comment")
tso("ap", "@parameter.outer", "outer parameter")
tso("ip", "@parameter.inner", "inner parameter")

-- key/value entries (JS/TS objects, JSON, YAML, TOML, Lua tables, Python dicts
-- and kwargs) and JSX/HTML attributes, using the @entry/@key/@value captures in
-- after/queries. Key and value come from the innermost entry around the cursor,
-- so `civ` works with the cursor on the key and `cik` with it on the value
local function select_entry_part(capture)
  local ok, parser = pcall(vim.treesitter.get_parser, 0, nil, { error = false })
  if not ok or not parser then
    return
  end
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  row = row - 1
  parser:parse({ row, row + 1 })
  local ltree = parser:language_for_range({ row, col, row, col })
  local query = vim.treesitter.query.get(ltree:lang(), "textobjects")
  if not query then
    return
  end

  local best, best_size
  for _, tree in ipairs(ltree:trees()) do
    for _, match in query:iter_matches(tree:root(), 0, row, row + 1) do
      local nodes = {}
      for id, matched in pairs(match) do
        nodes[query.captures[id]] = matched[#matched]
      end
      local entry, target = nodes["entry.outer"], nodes[capture]
      if entry and target and vim.treesitter.is_in_node_range(entry, row, col) then
        local _, _, start_byte = entry:start()
        local _, _, end_byte = entry:end_()
        if not best_size or end_byte - start_byte < best_size then
          best, best_size = target, end_byte - start_byte
        end
      end
    end
  end
  if not best then
    return
  end

  local sr, sc, er, ec = best:range()
  if ec == 0 then -- node ends at the start of a line: select up to the previous line's end
    er = er - 1
    ec = #vim.fn.getline(er + 1)
  end
  if vim.fn.mode():match("[vV\22]") then
    vim.cmd("normal! \27")
  end
  vim.api.nvim_win_set_cursor(0, { sr + 1, sc })
  vim.cmd("normal! v")
  vim.api.nvim_win_set_cursor(0, { er + 1, math.max(ec - 1, 0) })
end
for _, obj in ipairs({
  { "k", "key.outer", "key" },
  { "v", "value.outer", "value" },
  { "e", "entry.outer", "key/value entry" },
}) do
  for _, prefix in ipairs({ "a", "i" }) do
    map({ "x", "o" }, prefix .. obj[1], function()
      select_entry_part(obj[2])
    end, obj[3])
  end
end
require("treesitter-context").setup({ max_lines = 3, trim_scope = "outer" })

-- expand/shrink visual selection by one treesitter AST node (same engine behind the
-- builtin `an`/`in` textobjects, just bound to Tab for faster repeated presses)
map("x", "<Tab>", function()
  require("vim.treesitter._select").select_parent(vim.v.count1)
end, "Expand selection by one AST node")
map("x", "<S-Tab>", function()
  require("vim.treesitter._select").select_child(vim.v.count1)
end, "Shrink selection by one AST node")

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
    documentation = { window = { border = "single" } },
    menu = {
      border = "single",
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
  files = { hidden = true },
  grep = {
    hidden = true,
    rg_opts = "--column --line-number --no-heading --color=always --smart-case --max-columns=4096 -g '!.git' -e",
  },
})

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
  vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = function()
      vim.schedule(function()
        require("fzf-lua").files({ cwd = startup_dir })
      end)
    end,
  })
end

vim.pack.add({ "https://github.com/nvim-lualine/lualine.nvim" }, { confirm = false })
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
      {
        function()
          local buf = vim.api.nvim_get_current_buf()
          if vim.treesitter.highlighter.active[buf] then
            return "T"
          end
          return ""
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
  "https://github.com/nvim-mini/mini.notify",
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

-- keep non-file buffers (directories, quickfix) out of the tabline
vim.api.nvim_create_autocmd("FileType", {
  pattern = "qf",
  callback = function(args)
    vim.bo[args.buf].buflisted = false
  end,
})
vim.api.nvim_create_autocmd({ "BufAdd", "BufEnter" }, {
  callback = function(args)
    if vim.fn.isdirectory(vim.api.nvim_buf_get_name(args.buf)) == 1 then
      vim.bo[args.buf].buflisted = false
    end
  end,
})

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
vim.api.nvim_create_autocmd("FileType", {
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
require("mini.notify").setup({ lsp_progress = { enable = false } })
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
    { ",dl", desc = "Toggle LSP lines" },
    { ",D", group = "Debug" },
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

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown", "markdoc" },
  callback = function(args)
    vim.opt_local.linebreak = true
    vim.opt_local.conceallevel = 2
    vim.opt_local.spell = true
    -- soft-wrap prose instead of hard-wrapping it while typing (`c` covers list
    -- items and blockquotes, which 'comments' treats as comment leaders)
    vim.opt_local.formatoptions:remove("tc")

    if args.file:match("%.mdx$") then
      mdx_mask_spell(args.buf)
      vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
        buffer = args.buf,
        group = vim.api.nvim_create_augroup("mdx_nospell_" .. args.buf, {}),
        callback = function()
          mdx_mask_spell(args.buf)
        end,
      })
    end
  end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function()
    vim.hl.on_yank()
  end,
})

-- continue the comment leader on <Enter> (e.g. aligns " * " in /* */ blocks),
-- using each filetype's `comments` option for the leader format
vim.api.nvim_create_autocmd("FileType", {
  callback = function()
    vim.opt_local.formatoptions:append("r")
  end,
})

-- let gq use Vim's built-in textwidth reflow instead of LSP range-formatting
-- (conform.nvim + ,lf already handle LSP-based formatting)
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    vim.bo[args.buf].formatexpr = ""
  end,
})

vim.pack.add({ "https://github.com/nvim-mini/mini.files" }, { confirm = false })
require("mini.files").setup({ options = { use_as_default_explorer = false } })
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
map("n", "[g", "<Cmd>Gitsigns prev_hunk<CR>", "Previous hunk")
map("n", "]g", "<Cmd>Gitsigns next_hunk<CR>", "Previous hunk")

vim.pack.add({ "https://github.com/stevearc/conform.nvim" }, { confirm = false })
require("conform").setup({
  formatters_by_ft = vim.tbl_extend("error", {
    javascript = { "prettierd", "prettier", stop_after_first = true },
    typescript = { "prettierd", "prettier", stop_after_first = true },
    javascriptreact = { "prettierd", "prettier", stop_after_first = true },
    typescriptreact = { "prettierd", "prettier", stop_after_first = true },
    css = { "prettierd", "prettier", stop_after_first = true },
    html = { "prettierd", "prettier", stop_after_first = true },
    markdown = { "prettierd", "prettier", stop_after_first = true },
    lua = { "stylua", lsp_format = "never" },
    python = { "black" },
    rust = { "rustfmt", lsp_format = "fallback" },
    bash = { "shfmt", lsp_format = "fallback" },
    ["_"] = { "trim_whitespace" },
  }, platform.formatters_by_ft or {}),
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
require("mason-lspconfig").setup()
require("mason-tool-installer").setup({
  ensure_installed = vim.list_extend(vim.tbl_keys(lsp_servers), { "js-debug-adapter" }),
})

for server, config in pairs(lsp_servers) do
  vim.lsp.config(server, { settings = config })
end

-- Markdoc language server, built from my fork.
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == "markdoc-language-server" and (kind == "install" or kind == "update") then
      vim.notify("Building markdoc-language-server...")
      local build = "npm ci && (cd server && npm ci) && (cd client && npm ci) && npm run build"
      vim.system({ "sh", "-c", build }, { cwd = ev.data.path }, function(result)
        vim.schedule(function()
          if result.code == 0 then
            vim.notify("Built markdoc-language-server; reopen Markdoc files to attach")
          else
            vim.notify("markdoc-language-server build failed:\n" .. result.stderr, vim.log.levels.ERROR)
          end
        end)
      end)
    end
  end,
})
vim.pack.add({ "https://github.com/jil-stripe/markdoc-language-server" }, { confirm = false })

-- Not enabled here: lua/platform.lua or lua/local.lua adds a root_dir and
-- initialization options for the projects that use it, then enables it.
vim.lsp.config("markdoc_ls", {
  cmd = { "node", vim.pack.get({ "markdoc-language-server" })[1].path .. "/dist/server/wrapper.js", "--stdio" },
  filetypes = { "markdown", "markdoc" },
})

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
map("n", ",lr", vim.lsp.buf.rename, "Rename symbol")
map("n", ",la", vim.lsp.buf.code_action, "Code actions")
map("n", ",dd", vim.diagnostic.open_float, "Show diagnostics")
map("n", "K", vim.lsp.buf.hover, "Show hover information")
map("n", "gd", vim.lsp.buf.definition, "Go to definition")
map("n", "gr", vim.lsp.buf.references, "Go to references")
map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
map("n", "gi", vim.lsp.buf.implementation, "Go to implementation")
map("n", "gt", vim.lsp.buf.type_definition, "Go to type definition")

vim.pack.add({
  "https://github.com/kevinhwang91/promise-async",
  "https://github.com/kevinhwang91/nvim-ufo",
}, { confirm = false })
require("ufo").setup({
  provider_selector = function()
    return { "lsp", "indent" }
  end,
})
map("n", "zR", require("ufo").openAllFolds, "Open all folds")
map("n", "zM", require("ufo").closeAllFolds, "Close all folds")
vim.o.fillchars = "eob: ,fold: ,foldopen:,foldsep: ,foldinner: ,foldclose:"

vim.pack.add({ "https://github.com/monaqa/dial.nvim" }, { confirm = false })
local augend = require("dial.augend")
require("dial.config").augends:register_group({
  default = {
    augend.integer.alias.decimal,
    augend.integer.alias.hex,
    augend.constant.alias.bool,
    augend.constant.alias.Bool,
  },
})
map("n", "<C-a>", "<Plug>(dial-increment)", "Increment")
map("n", "<C-x>", "<Plug>(dial-decrement)", "Decrement")
map("v", "<C-a>", "<Plug>(dial-increment)", "Increment")
map("v", "<C-x>", "<Plug>(dial-decrement)", "Decrement")
map("v", "g<C-a>", "<Plug>(dial-g-increment)", "Increment (sequential)")
map("v", "g<C-x>", "<Plug>(dial-g-decrement)", "Decrement (sequential)")

vim.pack.add({
  "https://github.com/mfussenegger/nvim-dap",
  "https://github.com/nvim-neotest/nvim-nio",
  "https://github.com/rcarriga/nvim-dap-ui",
}, { confirm = false })

local dap = require("dap")
local dapui = require("dapui")

dapui.setup()

-- auto open/close UI with debug sessions
dap.listeners.before.attach.dapui_config = function()
  dapui.open()
end
dap.listeners.before.launch.dapui_config = function()
  dapui.open()
end
dap.listeners.before.event_terminated.dapui_config = function()
  dapui.close()
end
dap.listeners.before.event_exited.dapui_config = function()
  dapui.close()
end

-- arrow keys for stepping — only active while a debug session is running
dap.listeners.after.event_initialized["dap_step_keymaps"] = function()
  vim.keymap.set("n", "<Down>", dap.step_over, { desc = "Debug: Step over" })
  vim.keymap.set("n", "<Right>", dap.step_into, { desc = "Debug: Step into" })
  vim.keymap.set("n", "<Left>", dap.step_out, { desc = "Debug: Step out" })
  vim.keymap.set("n", "<Up>", dap.restart_frame, { desc = "Debug: Restart frame" })
end

local function remove_step_keymaps()
  pcall(vim.keymap.del, "n", "<Down>")
  pcall(vim.keymap.del, "n", "<Right>")
  pcall(vim.keymap.del, "n", "<Left>")
  pcall(vim.keymap.del, "n", "<Up>")
end

dap.listeners.before.event_terminated["dap_step_keymaps"] = remove_step_keymaps
dap.listeners.before.event_exited["dap_step_keymaps"] = remove_step_keymaps

map("n", ",Dd", dap.continue, "Debug: Continue / Start")

-- ,D group: breakpoints, UI, REPL, eval
map("n", ",Db", dap.toggle_breakpoint, "Toggle breakpoint")
map("n", ",DB", function()
  dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
end, "Conditional breakpoint")
map("n", ",Du", dapui.toggle, "Toggle DAP UI")
map("n", ",Dr", dap.repl.toggle, "Toggle REPL")
map("n", ",Dl", dap.run_last, "Run last")
map({ "n", "v" }, ",De", dapui.eval, "Eval expression")

dap.adapters["pwa-node"] = {
  type = "server",
  host = "localhost",
  port = "${port}",
  executable = {
    command = "node",
    args = {
      vim.fn.stdpath("data") .. "/mason/packages/js-debug-adapter/js-debug/src/dapDebugServer.js",
      "${port}",
    },
  },
}

map("n", ",zz", vim.pack.update, "Update plugins")

if platform.setup then
  platform.setup()
end

-- Per-machine overrides (gitignored). Checked for explicitly so errors in it still surface.
if vim.uv.fs_stat(vim.fn.stdpath("config") .. "/lua/local.lua") then
  require("local")
end
