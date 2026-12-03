vim.pack.add({ { src = "https://github.com/nvim-treesitter/nvim-treesitter", name = "treesitter" } })

-- 已装 parser 清单（site/parser 下的 .so）。新机器首次启动时，缺的 parser 由
-- FileType 触发后再按需安装；这里只登记，不在启动路径上同步下载。
vim.api.nvim_create_autocmd("FileType", {
	callback = function(args)
		pcall(vim.treesitter.start, args.buf)
	end,
})
