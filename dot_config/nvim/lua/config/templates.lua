-- 轻量模板：仿 Obsidian Templater，把模板里的 {{占位符}} 替换后插入当前 buffer。
-- 目前只内置 Markdown 通用模板；新增模板在 lua/templates/ 下加文件并在 M.apply 里登记。

local M = {}

--- 渲染模板：替换 {{date}} {{time}} {{title}}
---@param template string 模板原文
---@param bufnr integer
---@return string
local function render(template, bufnr)
	local name = vim.api.nvim_buf_get_name(bufnr)
	local title = vim.fn.fnamemodify(name, ":t:r")
	if title == "" then
		title = "Untitled"
	end

	local now = os.date("*t")
	local date = string.format("%04d-%02d-%02d", now.year, now.month, now.day)
	local time = string.format("%02d:%02d", now.hour, now.min)

	return template
		:gsub("{{date}}", date)
		:gsub("{{time}}", time)
		:gsub("{{title}}", title)
end

--- 可用模板表：key 为命令里引用的名字
local templates = {
	md = function()
		return require("templates.md")
	end,
}

--- 新建空文件时按 filetype 自动套用的模板；key 为 filetype。
local auto_by_ft = {
	markdown = "md",
}

--- 把指定模板插入当前 buffer（光标位置），空 buffer 则整文件写入。
---@param name string 模板名（见 templates 表）
function M.apply(name)
	local loader = templates[name]
	if not loader then
		vim.notify(("模板不存在: %s"):format(name), vim.log.levels.ERROR)
		return
	end

	local bufnr = vim.api.nvim_get_current_buf()
	local text = render(loader(), bufnr)
	local lines = vim.split(text, "\n", { plain = true })

	-- 去掉模板末尾多余空行
	while #lines > 1 and lines[#lines] == "" do
		table.remove(lines)
	end

	local line_count = vim.api.nvim_buf_line_count(bufnr)
	local is_empty = line_count == 1 and vim.api.nvim_buf_get_lines(bufnr, 0, 1, true)[1] == ""

	if is_empty then
		vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
	else
		local row = vim.api.nvim_win_get_cursor(0)[1]
		vim.api.nvim_buf_set_lines(bufnr, row, row, false, lines)
	end
end

--- 新建空 buffer 时按 filetype 套模板。仅在 buffer 无内容、未修改时触发，
-- 避免覆盖已存在的笔记。
vim.api.nvim_create_autocmd("FileType", {
	callback = function(args)
		local name = auto_by_ft[vim.bo[args.buf].filetype]
		if not name then
			return
		end
		local line_count = vim.api.nvim_buf_line_count(args.buf)
		local first = vim.api.nvim_buf_get_lines(args.buf, 0, 1, true)[1] or ""
		if line_count == 1 and first == "" and not vim.bo[args.buf].modified then
			M.apply(name)
			-- FileType 发生在读取阶段，Vim 读完会把 modified 复位；这里延后置位，
			-- 否则模板只存在于 buffer、不算改动，:q / autosave 都会静默丢弃。
			vim.schedule(function()
				if vim.api.nvim_buf_is_valid(args.buf) then
					vim.bo[args.buf].modified = true
				end
			end)
		end
	end,
})

return M
