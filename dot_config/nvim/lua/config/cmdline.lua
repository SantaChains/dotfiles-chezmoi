-- 判断命令行是否是 shell 命令（`:!cmd`、`:%!jq`、`:'<,'>!sort`）。
-- 用途：blink.cmp 的 cmdline provider 在 shell 场景要关掉补全——nvim 的 shellcmd 补全会
-- 逐目录扫 PATH（本机 117 项，实测单词补全 3~4.8 秒），而 `:e` / `:help` / `/` 等命令行
-- 补全完全不需要 PATH扫描，必须保持可用。判定只看字符，便于测试。
local M = {}

-- `!` 之前允许出现 ex 命令的范围/文件名修饰符：数字、`,`、`;`、`%`、`.`、`$`、
-- 标记 `'x`/`'<,'>`、偏移 `+`/`-`。命令名本身（`normal`、`e`、`q`）不在其中，
-- 所以 `:normal!` `:e!` `:q!` 这些带 bang 的普通命令不会被误判成 shell。
local RANGE_PREFIX = "^[0-9,;.$%%'<>+%-]*!"

--- 是否 shell 命令行。
--- @param cmdtype string vim.fn.getcmdtype() 的返回值（`:` 为 ex 命令行）
--- @param line string vim.fn.getcmdline() 的返回值
--- @return boolean
function M.is_shell(cmdtype, line)
	if cmdtype ~= ":" or type(line) ~= "string" then
		return false
	end
	return line:match(RANGE_PREFIX) ~= nil
end

return M
