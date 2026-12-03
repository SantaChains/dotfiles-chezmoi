-- 光标右移一格，行末钳住不越界。
-- 与 config/tabout.lua（只跳闭合符/逗号）不同：这里是无条件越过右侧一个字符，
-- 供"接受补全后右移一格"使用。判定只按字节列，多字节正文不影响。
local M = {}

--- 计算右移后的字节列（0-based）。不移动光标，便于测试。
--- @param line string 当前行内容
--- @param col integer 0-based 字节列（插入模式光标所在位置）
--- @return integer|nil 目标列；nil 表示输入非法；行末返回原列（钳住）
function M.right_target(line, col)
	if not line or type(col) ~= "number" or col < 0 or col > #line then
		return nil
	end
	if col < #line then
		return col + 1
	end
	return col
end

--- 光标右移一格；已在行末则不动。返回是否移动过（blink keymap 用它判断）。
function M.move_right_clamped()
	local row, col = unpack(vim.api.nvim_win_get_cursor(0))
	local target = M.right_target(vim.api.nvim_get_current_line(), col)
	if not target or target == col then
		return false
	end
	vim.api.nvim_win_set_cursor(0, { row, target })
	return true
end

return M
