vim.pack.add({
	{ src = "https://github.com/okuuva/auto-save.nvim", name = "autosave" },
	-- remember.nvim 只做"重开文件后恢复上次光标位置"（lastplace），不做会话恢复；
	-- 会话存取由 mini.sessions 接管（见 utils/mini.lua）。
	{ src = "https://github.com/vladdoster/remember.nvim", name = "remember" },
	{ src = "https://github.com/Aasim-A/scrollEOF.nvim", name = "scrolleof" },
	{ src = "https://github.com/folke/flash.nvim", name = "flash" },
	{ src = "https://github.com/mbbill/undotree", name = "undotree" },
})

-- flash: 开两个开关 —— 搜时出标签 + f/t 多目标出标签
require("flash").setup({
	modes = {
		-- / 搜索时直接给所有匹配打标签（搜索中可用 <C-s> 关闭，见 config/binds.lua）
		search = { enabled = true },
		-- f / F / t / T 命中多处时为每个匹配显示标签，按标签选一个
		char = { jump_labels = true },
	},
})

require("auto-save").setup({
	enabled = true,
	trigger_events = {
		immediate_save = { "BufLeave", "FocusLost", "QuitPre", "VimSuspend" },
		defer_save = { "InsertLeave" }, -- save after debounce
		cancel_deferred_save = { "InsertEnter" }, -- cancel pending save
	},
	debounce_delay = 1000,
	-- noautocmd 必须为 false（默认）：自动保存要触发 BufWritePre，
	-- 否则 conform 的 format_on_save 和 Go organize-imports 在自动保存时全被跳过。
})

-- enable remember
require("remember").setup({})

-- enable scrolleof
require("scrollEOF").setup({
	-- The pattern used for the internal autocmd to determine
	-- where to run scrollEOF. See https://neovim.io/doc/user/autocmd.html#autocmd-pattern
	pattern = "*",
	-- Whether or not scrollEOF should be enabled in insert mode
	insert_mode = false,
	-- Whether or not scrollEOF should be enabled in floating windows
	floating = true,
	-- List of filetypes to disable scrollEOF for.
	disabled_filetypes = { "terminal" },
	-- List of modes to disable scrollEOF for. see https://neovim.io/doc/user/builtin.html#mode()
	disabled_modes = { "t", "nt" },
})

-- Undotree keymap (undotree is a VimScript plugin, use its command)
vim.keymap.set("n", "<leader>u", ":UndotreeToggle<CR>", { desc = "Toggle undo tree" })
