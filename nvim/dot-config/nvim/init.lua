-- Stowed to ~/.config/nvim/init.lua (macOS, Linux).
-- On Windows copy to ~/AppData/Local/nvim/init.lua.
-- Delete the old init.vim, or nvim will warn about both files.

local o = vim.opt

-- Leader key (must be set before lazy.setup)
vim.g.mapleader = ","

-- Core
o.number = true
o.relativenumber = true
o.laststatus = 2
o.modeline = false
o.mouse = "a"
o.wrap = false
o.expandtab = true
o.tabstop = 4
o.softtabstop = 4
o.shiftwidth = 4
o.shiftround = true
o.smarttab = true
o.autoindent = true
o.copyindent = true
o.backspace = { "indent", "eol", "start" }
o.ignorecase = true
o.smartcase = true
o.hlsearch = true
o.incsearch = true
o.scrolloff = 5
o.sidescrolloff = 5
o.wildmenu = true
o.wildmode = { "longest:full", "full" }
o.hidden = true
o.undofile = true
o.cursorline = true
o.ruler = true
o.fileencodings = { "utf-8", "cp1251", "cp866", "koi8-r" }
o.background = "dark"
o.termguicolors = true
o.clipboard:append("unnamedplus")

-- Russian input method for Insert mode
o.keymap = "russian-jcukenwin"
o.iminsert = 0
o.imsearch = 0

-- Russian keyboard layout support in Normal and Visual modes
local ru = "ёйцукенгшщзхъфывапролджэячсмитьбю"
local en = "`qwertyuiop[]asdfghjkl;'zxcvbnm,."
local RU = "ЁЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮ"
local EN = '~QWERTYUIOP{}ASDFGHJKL:"ZXCVBNM<>'
o.langmap = ru .. ";" .. vim.fn.escape(en, [[,;\]]) .. "," .. RU .. ";" .. vim.fn.escape(EN, [[,;\]])

-- Status line
o.statusline = [[%<%f %h%w%m%r%y%=L:%l/%L (%p%%) C:%c%V B:%o F:%{foldlevel('.')}]]

-- Save with sudo using :w!!
vim.keymap.set("c", "w!!", "w !sudo tee % >/dev/null")

-- Cycle through `list`, one step per call, remembering position per buffer.
local function rotate(var, list, apply)
  local i = vim.b[var] or 0
  apply(list[i + 1])
  vim.b[var] = (i + 1) % #list
end

local encodings = { "koi8-r", "cp1251", "cp866", "utf-8", "ucs-2le" }

-- File format cycle: F7
vim.keymap.set("n", "<F7>", function()
  rotate("fformatindex", { "unix", "dos", "mac" }, function(f)
    vim.bo.fileformat = f
    print("fileformat=" .. vim.bo.fileformat)
  end)
end)

-- Re-read current file using the next encoding: F8
vim.keymap.set("n", "<F8>", function()
  rotate("readencindex", encodings, function(e)
    vim.cmd("edit ++enc=" .. e)
    print("re-read using " .. e)
  end)
end)

-- Set the encoding used when writing: Ctrl-F8
vim.keymap.set("n", "<C-F8>", function()
  rotate("writeencindex", encodings, function(e)
    vim.bo.fileencoding = e
    print("fileencoding=" .. vim.bo.fileencoding)
  end)
end)

-- Tab completion: literal Tab when not after a keyword, otherwise cycle candidates.
local function tab(dir)
  return function()
    local col = vim.fn.col(".") - 1
    if col == 0 or vim.fn.match(vim.fn.getline("."):sub(col, col), [[\k]]) < 0 then
      return "<Tab>"
    end
    return dir == "backward" and "<C-p>" or "<C-n>"
  end
end
vim.keymap.set("i", "<Tab>", tab("forward"), { expr = true })
vim.keymap.set("i", "<S-Tab>", tab("backward"), { expr = true })

-- Homebrew fzf integration (Apple Silicon path)
if vim.fn.isdirectory("/opt/homebrew/opt/fzf") == 1 then
  o.rtp:append("/opt/homebrew/opt/fzf")
end

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local out = vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath,
  })
  if vim.v.shell_error ~= 0 then
    error("lazy.nvim clone failed:\n" .. out)
  end
end
o.rtp:prepend(lazypath)

-- Plugins. Missing ones are installed automatically on startup.
require("lazy").setup({
  {
    "morhetz/gruvbox",
    priority = 1000,
    config = function()
      vim.cmd.colorscheme("gruvbox")
      -- After the colorscheme, or gruvbox resets it.
      vim.cmd("highlight lCursor guifg=NONE guibg=Cyan")
    end,
  },
  {
    "vim-airline/vim-airline",
    dependencies = { "vim-airline/vim-airline-themes" },
    init = function()
      vim.g.airline_theme = "gruvbox"
      vim.g.airline_powerline_fonts = 1
      vim.g["airline#extensions#branch#enabled"] = 1
      vim.g["airline#extensions#tabline#enabled"] = 1
    end,
  },
  "tpope/vim-surround",
  "tpope/vim-commentary",
  "tpope/vim-fugitive",
  {
    "dense-analysis/ale",
    init = function()
      vim.g.ale_linters_explicit = 0
      vim.g.ale_sign_error = "✗"
      vim.g.ale_sign_warning = "⚠"
      vim.g.ale_echo_msg_format = "[%linter%] %s"
      vim.g.ale_fix_on_save = 0
      vim.g.ale_lint_on_text_changed = "normal"
      vim.g.ale_lint_on_save = 1
    end,
  },
  "mbbill/undotree",
  "junegunn/fzf.vim",
}, {
  install = { colorscheme = { "gruvbox", "habamax" } },
  performance = { rtp = { reset = false } }, -- keeps the Homebrew fzf path above
})
