vim.pack.add({
	{ src = "https://github.com/neovim/nvim-lspconfig", name = "lspconfig" },
	{ src = "https://github.com/saghen/blink.cmp", name = "blink" },
	{ src = "https://github.com/saghen/blink.lib", name = "blink-lib" },
	-- lazydev 顶层登记进 rtp：blink 静态 provider 配置在初始化期就解析
	-- `lazydev.integrations.blink`，惰性到 FileType 才 add 会导致 healthcheck 找不到模块。
	-- setup 仍在下方 lua FileType autocmd 里惰性触发。
	{ src = "https://github.com/folke/lazydev.nvim", name = "lazydev" },
})

-- 全局把 blink 的补全能力并入所有 LSP 客户端；不注入时服务器会按默认能力协商，
-- snippet 展开、文档详情等特性可能被关掉。
vim.lsp.config("*", {
	capabilities = require("blink.cmp").get_lsp_capabilities(),
})

-- 二进制兜底：cmd 首段不在 PATH 时不启动该服务器，避免每次打开对应文件都报
-- "is not executable"。未装的服务器在需要时再补（见 README LSP 段）。
local function cmd_if_exists(name, args)
	if vim.fn.executable(name) == 1 then
		return args and vim.list_extend({ name }, args) or { name }
	end
	return nil
end

vim.lsp.config("lua_ls", {
	cmd = cmd_if_exists("lua-language-server"),
	settings = {
		Lua = {
			-- Tell the server to let Neovim handle snippet expansion
			completion = {
				callSnippet = "Replace",
			},
			-- Use LuaJIT (which Neovim uses)
			runtime = {
				version = "LuaJIT",
			},
		},
	},
})

-- rust_analyzer：Windows 走 LspProxy 隔离；代理不可用时回退原生 rust-analyzer。
vim.lsp.config("rust_analyzer", {
	cmd = vim.fn.has("win32") == 1 and { "LspProxy", "--", "rust-analyzer" } or { "rust-analyzer" },
})

vim.lsp.config("gopls", {
	cmd = cmd_if_exists("gopls"),
	settings = {
		gopls = {
			gofumpt = true,
		},
	},
	flags = { debounce_text_changes = 150 },
})

vim.lsp.config("yamlls", {
	cmd = cmd_if_exists("yaml-language-server", { "--stdio" }),
	settings = {
		yaml = {
			schemas = {
				["https://json.schemastore.org/github-workflow.json"] = "/.github/workflows/*",
			},
		},
	},
})

vim.lsp.config("hls", {
	cmd = cmd_if_exists("hls"),
	settings = {
		haskell = {
			cabalFormattingProvider = "cabalfmt",
			formattingProvider = "ormolu",
		},
	},
	single_file_support = true,
})

vim.lsp.config("golangci_lint_ls", {
	cmd = cmd_if_exists("golangci-lint-langserver"),
})

vim.lsp.config("clangd", {
	-- clangd 靠 compile_commands.json 做精确分析；用 cmake 的项目建议：
	--   cmake -S. -Bbuild -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
	-- 然后把 build/compile_commands.json 拷/链接到项目根目录。
	cmd = cmd_if_exists("clangd", { "--background-index", "--clang-tidy", "--header-insertion=iwyu" }),
	root_markers = { "compile_commands.json", "compile_flags.txt", ".clangd", ".git" },
})

vim.lsp.config("ltex", {
	cmd = cmd_if_exists("ltex-ls"),
	diagnostics = { disable = { "missing-fields" } },
})

vim.lsp.config("emmet_language_server", {
	cmd = cmd_if_exists("emmet-language-server", { "--stdio" }),
})

vim.lsp.config("ts_ls", {
	cmd = cmd_if_exists("typescript-language-server", { "--stdio" }),
})

vim.lsp.config("pylsp", {
	cmd = cmd_if_exists("pylsp"),
})

vim.lsp.config("cssls", {
	cmd = cmd_if_exists("cssls", { "--stdio" }),
})

vim.lsp.config("svelte", {
	cmd = cmd_if_exists("svelte-language-server", { "--stdio" }),
})

vim.lsp.enable({
	"lua_ls",
	"ts_ls",
	"pylsp",
	"cssls",
	"clangd", -- C / C++
	"svelte",
	"rust_analyzer",
	"gopls",
	"golangci_lint_ls",
	"yamlls",
	"hls",
	"ltex",
	"emmet_language_server",
})

require("blink.cmp").build():pwait()

-- 跳闭合符号/逗号的判定在 config/tabout.lua（纯函数 + tests/tabout_spec.lua 覆盖）。
-- 只看光标右边的字符，所以 `foo(bar|)`、`[1, 2|]` 这类"对里已经有内容"的情况也能跳过。
local TabOut = require("config.tabout")
-- 接受补全后无条件右移一格（行末钳住）的纯函数在 config/move.lua。
local Move = require("config.move")

-- 接受补全后右移一格（行末钳住）。snippet 项的光标由片段引擎接管，不再挪动。
-- 必须在 accept() 的 callback 里读光标：blink v2 异步落地编辑，accept() 返回时
-- 光标仍是接受前位置。
local function accept_and_move_right(cmp)
	local list = require("blink.cmp.completion.list")
	local item = list.get_selected_item()
	local is_snippet = item ~= nil
		and item.insertTextFormat == vim.lsp.protocol.InsertTextFormat.Snippet
	return cmp.accept({
		callback = function()
			if is_snippet then
				return
			end
			Move.move_right_clamped()
		end,
	})
end

require("blink.cmp").setup({
	-- prefer_rust_*：rust 版模糊匹配器缺失时自动退回 Lua（不会因为新机器没编译而报错）
	fuzzy = { implementation = "prefer_rust_with_warning" },
	appearance = { use_nvim_cmp_as_default = true },

	keymap = {
		-- snippet 最先（否则 tabout 会把光标移出占位符），然后选下一项，再 tabout，最后 Tab 原生。
		-- 顺序要紧：select_next 在 tabout 前面，否则菜单弹着时 Tab 会被 tabout 截走，下一项永远触发不到。
		["<Tab>"] = {
			"snippet_forward",
			"select_next",
			function(cmp)
				-- 补全菜单/幽灵建议还在时不做 tabout：避免菜单开着把光标移出括号。
				-- 走到这里说明 snippet 无占位符、菜单也没有下一项可切；可见即阻断 fallback，
				-- 不插入原生 Tab 字符。
				if cmp.is_visible() then
					return true
				end
				return TabOut.jump()
			end,
			"fallback",
		},
		["<S-Tab>"] = { "snippet_backward", "select_prev", "fallback" },
		["<CR>"] = { "accept", "fallback" },
		-- 取消补全：隐藏菜单并撤销 auto_insert 预览；无候选时透传 fallback。
		-- <C-CR> 依赖终端上报 Ctrl+Enter 修饰，部分终端会把它当成裸 Enter；
		-- <C-e> 是 ASCII 控制字符，终端普遍可靠发送，作为同一动作的兜底入口。
		["<C-CR>"] = { "cancel", "fallback" },
		["<C-e>"] = { "cancel", "fallback" },
		["<S-CR>"] = { accept_and_move_right, "fallback" },
	},

	signature = {
		enabled = true,
		trigger = {
			show_on_trigger_character = true,
			show_on_insert_on_trigger_character = true,
		},
		window = { show_documentation = false },
	},

	-- 命令行补全（: / ? 等）：独立键位，不 inherit 顶层文本补全。
	-- 回车不接受补全，fallback 透传给原生命令行直接执行命令；
	-- Tab/S-Tab 接受/插入第一项并切换选项，Up/Down 切换（default preset 已绑）。
	cmdline = {
		keymap = {
			preset = "default",
			["<CR>"] = { "fallback" },
			["<C-CR>"] = { "cancel", "fallback" },
		},
		completion = { menu = { auto_show = true } },
	},

	completion = {
		trigger = {
			show_on_insert = true,
			show_on_trigger_character = true,
			show_on_keyword = true,
			show_on_backspace = true,
		},
		-- 选中项自动弹出文档（hover 详情），延迟比菜单略长以免抢焦点
		documentation = {
			auto_show = true,
			auto_show_delay_ms = 200,
		},
		list = {
			selection = {
				-- preselect=true：菜单一弹出就高亮第一项
				-- auto_insert=false：选中只移动高亮，不预写进缓冲区；回车才上屏
				preselect = true,
				auto_insert = false,
			},
		},
		menu = {
			auto_show = true,
			border = "rounded",
			min_width = 35,
			auto_show_delay_ms = 100,
		},
	},

	sources = {
		default = {
			"lsp",
			"snippets",
			"buffer",
			"path",
		},
		-- lazydev 只在 lua 文件类型生效，继承默认源；运行时由下方 autocmd 注册 provider。
		per_filetype = {
			lua = { inherit_defaults = true, "lazydev" },
		},
		providers = {
			lazydev = {
				name = "LazyDev",
				module = "lazydev.integrations.blink",
				score_offset = 100,
			},
		},
	},
})

-- 进入 lua 文件时再装 lazydev；用公开 API 注册 provider，不再整表二次 setup，
-- 避免覆盖首次 setup 的默认源顺序与其它配置。
vim.api.nvim_create_autocmd("FileType", {
	pattern = "lua",
	callback = function()
		require("lazydev").setup()
		local ok, cmp = pcall(require, "blink.cmp")
		if ok then
			local has = false
			pcall(function() has = cmp.get_config().sources.providers.lazydev ~= nil end)
			if not has then
				cmp.add_source_provider("lazydev", {
					name = "LazyDev",
					module = "lazydev.integrations.blink",
					score_offset = 100,
				})
				cmp.add_filetype_source("lua", "lazydev")
			end
		end
	end,
})
