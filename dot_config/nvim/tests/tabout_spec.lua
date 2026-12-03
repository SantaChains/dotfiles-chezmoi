-- tabout 判定逻辑的最小测试：nvim --headless -l tests/tabout_spec.lua
-- 纯函数级验证（不启动 blink、不依赖 UI）。
package.path = vim.fn.stdpath("config") .. "/lua/?.lua;" .. package.path

local tabout = require("config.tabout")

-- 旧实现（修复前 lspconfig.lua 里的逻辑），只用来证明哪些用例以前是坏的
local old_pair_close =
	{ ["("] = ")", ["["] = "]", ["{"] = "}", ['"'] = '"', ["'"] = "'", ["`"] = "`" }
local function old_skip_target(line, col)
	local close = old_pair_close[line:sub(col, col)]
	if close and line:sub(col + 1, col + 1) == close then
		return col + 1
	end
	return nil
end

-- {line, col, expected_target, note}
local cases = {
	-- 空对：旧实现也能过，保留做回归
	{ "foo()", 4, 5, "空括号" },
	{ '""', 1, 2, "空双引号" },
	{ "''", 1, 2, "空单引号" },
	{ "``", 1, 2, "空反引号" },

	-- 有内容：旧实现全部失效（左侧不是开符号）
	{ "foo(bar)", 7, 8, "括号里有内容" },
	{ "[1, 2]", 5, 6, "方括号里有内容" },
	{ '{k = v}', 6, 7, "花括号里有内容" },
	{ '"hello"', 6, 7, "字符串已写完" },
	{ "let x = 'a'", 10, 11, "单引号字符串已写完" },

	-- 逗号：跳过并吞掉后面的空白
	{ "f(a, b)", 3, 5, "逗号 + 一个空格" },
	{ "f(a,  b)", 3, 6, "逗号 + 两个空格" },
	{ "f(a,\tb)", 3, 5, "逗号 + 制表符" },
	{ "f(a,)", 3, 4, "逗号后直接闭括号" },

	-- 多字节正文不影响按字节定位
	{ "中文()", 7, 8, "CJK 前缀" },
	{ 'x = "中文"', 11, 12, "CJK 在引号内" },

	-- 不该跳的
	{ "", 0, nil, "空行" },
	{ "abc", 3, nil, "行尾" },
	{ "abc", 1, nil, "普通字符" },
	{ "x = 1;", 5, nil, "分号不在集合内" },
	{ "<>", 1, nil, "尖括号默认不跳（运算符语境）" },
	{ "a -> b", 3, nil, "-> 里的 > 不跳" },
	{ "中文", 6, nil, "行尾在 CJK 之后" },
}

local failed = 0
for _, case in ipairs(cases) do
	local line, col, expected, note = case[1], case[2], case[3], case[4]
	local got = tabout.skip_target(line, col)
	if got ~= expected then
		failed = failed + 1
		print(string.format("FAIL  %-28s col=%d  期望 %s  实际 %s", note, col, tostring(expected), tostring(got)))
	end
end

-- 回归证据：旧实现在"有内容"的四类里必然返回 nil
local old_broken = {
	{ "foo(bar)", 7 },
	{ "[1, 2]", 5 },
	{ '{k = v}', 6 },
	{ '"hello"', 6 },
}
for _, case in ipairs(old_broken) do
	if old_skip_target(case[1], case[2]) ~= nil then
		failed = failed + 1
		print("FAIL  old algorithm unexpectedly worked on " .. case[1])
	end
end

-- 真实 buffer 上的 jump()：验证 nvim_win_get/set_cursor 这条副作用路径。
-- 注意：这里在普通模式下跑，nvim_win_set_cursor 会把列钳到 #line-1，
-- 所以用例都在目标位置后面多放一个字符；真实使用发生在插入模式，可以落在行尾。
local buffer_cases = {
	{ "foo(bar);", 7, true, 8, "括号里有内容" },
	{ "f(a, b)", 3, true, 5, "逗号 + 空格" },
	{ "中文(),", 7, true, 8, "CJK 前缀" },
	{ "abc", 1, false, 1, "无符号可跳" },
	{ "x = 1;", 5, false, 5, "分号不跳" },
}
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "" })
for _, case in ipairs(buffer_cases) do
	local line, col, want_moved, want_col, note = case[1], case[2], case[3], case[4], case[5]
	vim.api.nvim_buf_set_lines(0, 0, -1, false, { line })
	vim.api.nvim_win_set_cursor(0, { 1, col })
	local moved = tabout.jump()
	local got_col = vim.api.nvim_win_get_cursor(0)[2]
	if moved ~= want_moved or got_col ~= want_col then
		failed = failed + 1
		print(string.format(
			"FAIL  jump %-16s 期望 moved=%s col=%d，实际 moved=%s col=%d",
			note, tostring(want_moved), want_col, tostring(moved), got_col
		))
	end
end

if failed > 0 then
	print(string.format("\n%d 个用例失败", failed))
	os.exit(1)
end
print(string.format("ok: %d 个判定用例 + %d 个 buffer 用例全部通过（含 4 个旧实现失效用例）", #cases, #buffer_cases))
