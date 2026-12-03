-- move 判定逻辑的最小测试：nvim --headless -l tests/move_spec.lua
-- 纯函数级验证（不启动 blink、不依赖 UI）。
package.path = vim.fn.stdpath("config") .. "/lua/?.lua;" .. package.path

local move = require("config.move")

-- {line, col, expected_target, note}
local cases = {
	-- 行中间：右移一格
	{ "abc", 1, 2, "普通字符中间" },
	{ "f(a, b)", 3, 4, "逗号后右移" },

	-- 行末：钳住，不越界
	{ "abc", 3, 3, "行末不越界" },
	{ "", 0, 0, "空行钳住" },
	{ "中文", 6, 6, "CJK 行末钳住" },

	-- 多字节正文按字节列
	{ "中文ab", 6, 7, "CJK 后接 ASCII" },

	-- 非法输入
	{ "abc", -1, nil, "负列" },
	{ "abc", 4, nil, "列超出行长" },
	{ nil, 0, nil, "空行内容" },
}

local failed = 0
for _, case in ipairs(cases) do
	local line, col, expected, note = case[1], case[2], case[3], case[4]
	local got = move.right_target(line, col)
	if got ~= expected then
		failed = failed + 1
		print(string.format("FAIL  %-20s col=%d 期望 %s 实际 %s", note, col, tostring(expected), tostring(got)))
	end
end

-- 真实 buffer 上的 move_right_clamped()：验证副作用路径。
-- 注意：这里在普通模式下跑，nvim_win_set_cursor 会把列钳到 #line-1，
-- 行末光标无法在普通模式模拟；行末钳制由上面的纯函数用例覆盖。
local buffer_cases = {
	{ "abc", 1, true, 2, "中间右移" },
	{ "", 0, false, 0, "空行不动" },
}
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "" })
for _, case in ipairs(buffer_cases) do
	local line, col, want_moved, want_col, note = case[1], case[2], case[3], case[4], case[5]
	vim.api.nvim_buf_set_lines(0, 0, -1, false, { line })
	vim.api.nvim_win_set_cursor(0, { 1, col })
	local moved = move.move_right_clamped()
	local got_col = vim.api.nvim_win_get_cursor(0)[2]
	if moved ~= want_moved or got_col ~= want_col then
		failed = failed + 1
		print(string.format(
			"FAIL  move %-14s 期望 moved=%s col=%d，实际 moved=%s col=%d",
			note, tostring(want_moved), want_col, tostring(moved), got_col
		))
	end
end

if failed > 0 then
	print(string.format("\n%d 个用例失败", failed))
	os.exit(1)
end
print(string.format("ok: %d 个判定用例 + %d 个 buffer 用例全部通过", #cases, #buffer_cases))
