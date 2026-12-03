-- Tab 跳过右侧的"闭合符号"。
--
-- 判定只看光标**右边**那个字符，不看左边：旧实现要求"左边是开符号、右边是配对的闭符号"，
-- 于是 `foo(bar|)`、`[1, 2|]`、`{k = v|}` 全部失效（左边是普通字符），只有刚刚自动配对出的
-- `(|)` 这种空对能跳过。闭合符号是 ASCII，按字节比较即安全，多字节正文不影响。
local M = {}

-- 与 mini.pairs 默认 mappings 的闭合符号一一对应：() [] {} "" '' ``
-- 改动 mini.pairs 的 pairs 时要同步这里。
local CLOSERS = {
	[")"] = true,
	["]"] = true,
	["}"] = true,
	['"'] = true,
	["'"] = true,
	["`"] = true,
}

-- 分隔符：跳过它并吞掉其后的空格/制表符，落到下一个参数开头（`f(a|,  b)` -> `f(a,  |b)`）。
local SEPARATORS = { [","] = true }

-- `<>` 故意不在列表里：`->`、`<>`、`>=`、`=>` 里的 `>` 是运算符本身，
-- 无条件跳过会吃掉真字符。真要支持 JSX/Svelte 标签，给 mini.pairs 配 `<`/`>` 后
-- 再把 `[">"] = true` 加进 CLOSERS。

--- 计算按 Tab 之后光标应落在的字节列（0-based）。不移动光标，便于测试。
--- @param line string 当前行内容
--- @param col integer 0-based 字节列（插入模式光标所在位置，即光标右侧字符的列）
--- @return integer|nil 目标列；nil 表示这里没什么可跳的
function M.skip_target(line, col)
	if not line or type(col) ~= "number" or col < 0 or col > #line then
		return nil
	end

	local next_char = line:sub(col + 1, col + 1)
	if next_char == "" then
		return nil
	end

	if CLOSERS[next_char] then
		return col + 1
	end

	if SEPARATORS[next_char] then
		local target = col + 1
		while line:sub(target + 1, target + 1):match("^[ \t]$") do
			target = target + 1
		end
		return target
	end

	return nil
end

--- 光标右移越过闭合符号/逗号。返回是否移动过（blink keymap 用它决定要不要走 fallback）。
function M.jump()
	local row, col = unpack(vim.api.nvim_win_get_cursor(0))
	local target = M.skip_target(vim.api.nvim_get_current_line(), col)
	if not target then
		return false
	end
	vim.api.nvim_win_set_cursor(0, { row, target })
	return true
end

return M
