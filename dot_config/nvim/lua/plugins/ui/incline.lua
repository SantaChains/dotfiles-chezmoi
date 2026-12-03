vim.pack.add({ { src = "https://github.com/b0o/incline.nvim", name = "incline" } })

-- 每窗口浮动文件名条：globalstatus 下多窗口时标出各自 buffer；单窗口自动隐藏。
-- 内容：devicons 图标 + 文件名 + 修改标记；不重复 lualine 的 branch/diagnostics/位置。
require("incline").setup({
	window = {
		placement = { vertical = "top", horizontal = "right" },
		padding = 1,
		margin = { horizontal = 1, vertical = 1 },
	},
	hide = {
		only_win = true, -- 只有一个窗口时不显示
		focused_win = false,
	},
	render = function(props)
		local name = vim.api.nvim_buf_get_name(props.buf)
		local filename = vim.fn.fnamemodify(name, ":t")
		if filename == "" then
			filename = "[No Name]"
		end

		local icon, color
		local ok, devicons = pcall(require, "nvim-web-devicons")
		if ok then
			icon, color = devicons.get_icon_color(filename, nil, { default = true })
		end

		local modified = vim.bo[props.buf].modified
		return {
			{ " " },
			icon and { icon .. " ", guifg = color } or "",
			{ filename },
			modified and { " *", guifg = "#f5c2e7", gui = "bold" } or "",
			{ " " },
		}
	end,
})
