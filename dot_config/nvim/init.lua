vim.g.mapleader = " "
vim.g.maplocalleader = ","

-- 远程插件提供者(rplugins):本配置没有 Node/Python/Perl/Ruby 写的远程插件,全部关闭
-- 消除 checkhealth 的 4 条 provider 警告。外部 LSP/工具(pyright 等)不受影响。
vim.g.loaded_node_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0

-- hydra 兼容桥：必须在任何插件 require 之前安装。
-- hydra（v1.0.3 旧布局与 master 新布局 lib/validate.lua）仍用 vim.validate{...} 旧签名
-- （上游 PR #72 未合并），且新版在模块加载时捕获 vim.validate 引用——桥若晚于插件
-- require 安装（如 lazy.nvim 提前加载 hydra），捕获到的是原函数，0.12+ 照报 deprecated。
-- 放在 init 最前段，保证任意插件管理器 / hydra 版本下都被拦截。上游修好整段可删。
local _validate = vim.validate
vim.validate = function(a, b, c, d, e)
	if type(a) == "table" and b == nil then
		for name, spec in pairs(a) do
			_validate(name, spec[1], spec[2], spec[3], spec[4])
		end
		return
	end
	return _validate(a, b, c, d, e)
end

-- Scrolloff：随窗口高度变化，resize 后重算（vim.o.lines 只在启动时读一次会过期）
local function screen_scrolloff()
	return math.max(0, math.floor(vim.o.lines / 2) - 3)
end
vim.opt.scrolloff = screen_scrolloff()
vim.api.nvim_create_autocmd("VimResized", {
	callback = function()
		vim.opt.scrolloff = screen_scrolloff()
	end,
})

-- Must be set before plugins that depend on it (colorizer)
vim.opt.termguicolors = true
vim.opt.hlsearch = false

require("plugins.init")
require("config.autocmd")
require("config.binds")
require("config.templates")
-- hydra 的入口映射必须晚于 binds 建，否则被 binds 里的同名前缀映射覆盖
require("config.hydra")

-- Colorscheme（透明背景由 catppuccin 的 transparent_background 负责）
vim.cmd.colorscheme("catppuccin")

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

-- 本地项目配置：加载目录内 .nvim.lua / .exrc / .nvimrc。
-- 安全门是 :trust 信任库（editing.txt §12）：未登记的文件不执行；不要对陌生仓库放开。
vim.o.exrc = true

-- Ignore case
vim.o.ignorecase = true
vim.o.smartcase = true

-- 折叠：用 treesitter 解析（0.12 原生），默认全部展开
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"

-- 状态栏默认预留变更/诊断列，避免 hunk 标识触发时行号列跳动
vim.opt.signcolumn = "yes"
