-- shell 命令行判定逻辑的最小测试：nvim --headless -l tests/cmdline_spec.lua
-- 纯函数级验证（不启动 blink、不依赖 UI）。
package.path = vim.fn.stdpath("config") .. "/lua/?.lua;" .. package.path

local cmdline = require("config.cmdline")

-- {cmdtype, getcmdline() 内容, 期望, note}
local cases = {
	-- shell 命令：要跳过补全
	{ ":", "!", true, "裸 :!" },
	{ ":", "!ls -la", true, ":! 后带命令" },
	{ ":", "%!jq .", true, ":%! 过滤整个文件" },
	{ ":", "'<,'>!sort", true, "可视选区过滤" },
	{ ":", "5,10!sort", true, "行范围过滤" },
	{ ":", ".,$!fmt", true, "相对范围到文件尾" },
	{ ":", "5!sort", true, "单个行号" },
	{ ":", "!!", true, "重复上一条 shell 命令" },

	-- 普通 ex 命令：补全必须保持
	{ ":", "e ~/notes.md", false, ":e 文件" },
	{ ":", "help lua", false, ":help 补全" },
	{ ":", "set shiftwidth", false, ":set 选项补全" },
	{ ":", "normal! w", false, "normal! 不是 shell" },
	{ ":", "e!", false, "e! 强制编辑" },
	{ ":", "q!", false, "q! 强制退出" },
	{ ":", "w!", false, "w! 强制写" },
	{ ":", "%s/a!/b/", false, "bang 出现在参数里" },
	{ ":", "", false, "空命令行" },

	-- 非 ex 命令行：一律不参与判定
	{ "/", "pattern", false, "搜索正向" },
	{ "?", "pattern", false, "搜索反向" },
	{ "@", "some-reg", false, "寄存器命令行" },
	{ "", "", false, "不在命令行" },

	-- 非法输入
	{ nil, "!ls", false, "cmdtype 为 nil" },
	{ ":", nil, false, "line 为 nil" },
}

local failed = 0
for _, case in ipairs(cases) do
	local cmdtype, line, expected, note = case[1], case[2], case[3], case[4]
	local got = cmdline.is_shell(cmdtype, line)
	if got ~= expected then
		failed = failed + 1
		print(string.format("FAIL  %-24s 期望 %s 实际 %s", note, tostring(expected), tostring(got)))
	end
end

if failed > 0 then
	print(string.format("\n%d 个用例失败", failed))
	os.exit(1)
end
print(string.format("ok: %d 个判定用例全部通过", #cases))
