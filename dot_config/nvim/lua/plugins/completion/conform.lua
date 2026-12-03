vim.pack.add({
	{ src = "https://github.com/stevearc/conform.nvim", name = "conform" },
})

require("conform").setup({
	formatters_by_ft = {
		lua = { "stylua" },
		javascript = { "prettier" },
		typescriptreact = { "prettier" },
		typescript = { "prettier" },
		markdown = { "prettier" },
		html = { "prettier" },
		svelte = { "prettier" },
		python = { "black" },
		css = { "prettier" },
		rust = { "rustfmt" },
		-- C / C++：无独立 formatter 时回退 LSP(clangd) 格式化
		c = { "clang_format" },
		cpp = { "clang_format" },
	},
	-- 保存格式化：无 formatter 的 ft 回退 LSP；超时不阻塞保存
	format_on_save = {
		timeout_ms = 500,
		lsp_format = "fallback",
	},
	undojoin = true,
})

-- Diagnostics 外观：virtual_text 图标 + underline；signs 关闭。
-- 实际诊断来源是各 LSP 客户端；未接入 nvim-lint（linters_by_ft 为空，接入后再加回 BufWritePost 触发）。
vim.diagnostic.config({
	virtual_text = {
		spacing = 4,
		prefix = function(diagnostic)
			local icons = {
				[vim.diagnostic.severity.ERROR] = " ",
				[vim.diagnostic.severity.WARN] = "󰉀 ",
				[vim.diagnostic.severity.INFO] = " ",
				[vim.diagnostic.severity.HINT] = "󰌵 ",
			}
			return icons[diagnostic.severity] or ""
		end,
	},
	signs = false,
	underline = true,
	update_in_insert = false,
})

-- 手动格式化：可视/普通模式均可，无 formatter 时回退 LSP
vim.keymap.set({ "n", "x" }, "<leader>cf", function()
	require("conform").format({ lsp_format = "fallback" })
end, { desc = "Format buffer" })
