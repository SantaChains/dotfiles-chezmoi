vim.pack.add({
	{ src = "https://github.com/folke/noice.nvim", name = "noice" },
	{ src = "https://github.com/MunifTanjim/nui.nvim", name = "nui" },
	{ src = "https://github.com/rcarriga/nvim-notify", name = "notify" },
})

-- notify.setup returns its config table, not a callable; assign the module itself
require("notify").setup({
	background_colour = "#000000",
	render = "compact",
	stages = "slide",
})
vim.notify = require("notify")
require("noice").setup({
	-- 关掉 noice 的消息接管，交换给原生的 cmdline 回显。
	-- 原来 view = "mini" 是右下角一个 row=-1、timeout=2000 的浮窗（noice/config/views.lua:166），
	-- 在命令行 popup + lualine/incline 这套配置下不可见，于是 :set nu? / :echo / :! 的回显
	-- 全部消失。noice 自己的默认 view 是 "notify"，这里不跟它走：直接停止拦截 msg_show，
	-- 回显回到 cmdheight 行，行为最可预期。
	-- 想恢复 noice 消息 UI，把 enabled 改回 true，并把 view 设成 "notify"（别再设 "mini"）。
	messages = {
		enabled = false,
		view = "notify",
		view_error = "notify", -- view for errors
		view_warn = "notify", -- view for warnings
		view_history = "messages", -- view for :messages
		view_search = "virtualtext", -- view for search count messages. Set to `false` to disable
	},
	notify = {
		enabled = true,
		view = "notify",
	},
	lsp = {
		-- noice 接管 LSP UI(消除 checkhealth 四条 WARNING):
		-- hover/signature 走 noice 弹窗,markdown 渲染经 noice 处理
		override = {
			["vim.lsp.util.convert_input_to_markdown_lines"] = true,
			["vim.lsp.util.stylize_markdown"] = true,
		},
		hover = {
			enabled = true,
		},
		signature = {
			enabled = true,
		},
	},
	presets = {
		long_message_to_split = true, -- long messages will be sent to a split
		inc_rename = false, -- enables an input dialog for inc-rename.nvim
		lsp_doc_border = false, -- add a border to hover docs and signature help
	},
})
