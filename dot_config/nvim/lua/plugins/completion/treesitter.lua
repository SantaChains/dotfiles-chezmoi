vim.pack.add({ { src = "https://github.com/nvim-treesitter/nvim-treesitter", name = "treesitter" } })

-- parser 不由本配置安装：vim.treesitter.start 只认 stdpath("data")/site/parser 下
-- 已有的 .so，缺 parser 时 pcall 静默跳过（本机缺 go/haskell）。装 parser 用
-- nvim-treesitter 的安装命令，或手工把 .so 放进上述目录，不要指望打开文件时自动下载。
vim.api.nvim_create_autocmd("FileType", {
	callback = function(args)
		pcall(vim.treesitter.start, args.buf)
	end,
})
