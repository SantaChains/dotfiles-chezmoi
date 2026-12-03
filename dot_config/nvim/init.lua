vim.g.mapleader = " "
vim.g.maplocalleader = ","

-- 远程插件提供者(rplugins):本配置没有 Node/Python/Perl/Ruby 写的远程插件,全部关闭
-- 消除 checkhealth 的 4 条 provider 警告。外部 LSP/工具(pyright 等)不受影响。
vim.g.loaded_node_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0

-- Scrolloff
local scrolloff = math.floor(vim.o.lines / 2) - 3
vim.opt.scrolloff = scrolloff

-- Must be set before plugins that depend on it (colorizer)
vim.opt.termguicolors = true
vim.opt.hlsearch = false
vim.opt.incsearch = true

require("plugins.init")
require("config.autocmd")
require("config.binds")
require("config.templates")
-- hydra 的入口映射必须晚于 binds 建，否则被 binds 里的同名前缀映射覆盖
require("config.hydra")

-- Colorscheme
vim.cmd.colorscheme("catppuccin")

-- Transparent background fallback
vim.api.nvim_create_augroup("user_colors", { clear = true })
vim.api.nvim_create_autocmd("ColorScheme", {
	group = "user_colors",
	callback = function()
		vim.api.nvim_set_hl(0, "Normal", { ctermbg = "NONE", guibg = "NONE" })
	end,
})

-- Line numbers
vim.opt.cursorline = true
vim.wo.relativenumber = true
vim.wo.number = true

-- Windows
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.o.winborder = "rounded"

-- Sane tab management
-- expandtab=true：与 conform 的 stylua/prettier/rustfmt 输出对齐，避免保存后 Tab/空格来回跳。
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true

-- Undo management
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.writebackup = false
local undodir = vim.fn.expand("~") .. "/.vim/undodir"
vim.fn.mkdir(undodir, "p")
vim.opt.undodir = undodir
vim.opt.undofile = true

-- Clipboard + Fold
vim.opt.clipboard = "unnamedplus"
vim.opt.foldlevelstart = 99

-- Mouse + autoread
vim.opt.mouse = "a"
vim.opt.autoread = true

-- Nowrap
vim.opt.wrap = false

-- Indent
vim.o.autoindent = true

-- 保证文件末尾留一个换行；不改动已有行尾
vim.opt.fixendofline = true

-- 撤销时不重新应用折叠，避免撤销后代码块被意外折叠
vim.opt.undolevels = 1000

-- 本地项目配置：加载目录内 .nvim.lua / .exrc / .nvimrc。
-- secure 强制信任校验：未用 :trust 登记的 exrc 不执行；exrc 可跑任意代码，不要对陌生仓库放开。
vim.o.exrc = true
vim.o.secure = true

-- Ignore case
vim.o.ignorecase = true
vim.o.smartcase = true

-- 折叠：用 treesitter 解析（0.12 原生），默认全部展开
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"

-- 状态栏默认预留变更/诊断列，避免 hunk 标识触发时行号列跳动
vim.opt.signcolumn = "yes"
