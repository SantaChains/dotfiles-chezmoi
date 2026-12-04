-- Autocommand to check git status
vim.api.nvim_create_autocmd("VimEnter", {
	callback = function()
		-- 异步判断是否为 git 仓库并 fetch，避免在启动路径上同步起进程。
		-- rev-list 在无上游时会报错，取首个数字计数即可。
		vim.fn.jobstart("git rev-parse --is-inside-work-tree", {
			on_exit = function(_, code)
				if code ~= 0 then
					return
				end
				vim.fn.jobstart("git fetch", {
					on_exit = function()
						local count = tonumber(vim.fn.system("git rev-list --count HEAD..@{u}"):match("%d+"))
						if count and count > 0 then
							vim.schedule(function()
								vim.notify(
									"󰊢 " .. count .. " new commit(s) available on remote.",
									vim.log.levels.INFO,
									{ title = "Git Status", icon = "󰊢" }
								)
							end)
						end
					end,
				})
			end,
		})
	end,
})

local cursorline_group = vim.api.nvim_create_augroup("CursorLineControl", { clear = true })

vim.api.nvim_create_autocmd({ "WinEnter", "BufEnter" }, {
	group = cursorline_group,
	callback = function()
		vim.opt_local.cursorline = true
	end,
})

vim.api.nvim_create_autocmd({ "WinLeave" }, {
	group = cursorline_group,
	callback = function()
		vim.opt_local.cursorline = false
	end,
})

local group = vim.api.nvim_create_augroup("autosave", {})

-- Notification to say when a file is saved by autosave
vim.api.nvim_create_autocmd("User", {
	pattern = "AutoSaveWritePre",
	group = group,
	callback = function(opts)
		if opts.data.saved_buffer ~= nil then
			local filename = vim.fn.expand("%:t")
			print("Saved '" .. filename .. "' at " .. vim.fn.strftime("%H:%M:%S"))
		end
	end,
})

-- Notification when enabling/disabling autosave for a buffer
vim.api.nvim_create_autocmd("User", {
	pattern = "AutoSaveEnable",
	group = group,
	callback = function()
		print("AutoSave enabled")
	end,
})

vim.api.nvim_create_autocmd("User", {
	pattern = "AutoSaveDisable",
	group = group,
	callback = function()
		print("AutoSave disabled")
	end,
})

-- Center cursor on screen whenver insert mode is activated
-- (Stops fucky wucky shit with scrollEOF)
vim.api.nvim_create_autocmd("InsertEnter", {
	callback = function()
		vim.cmd("normal! zz")
	end,
})

-- Go: save 时整理导入。buf_request_sync 聚合多客户端，按 client.offset_encoding
-- 应用 workspace edit；私有 _get_offset_encoding 与已弃用的 buf.execute_command 不再使用。
vim.api.nvim_create_autocmd("BufWritePre", {
	pattern = { "*.go" },
	callback = function()
		local params = vim.lsp.util.make_range_params(nil, "utf-16")
		params.context = { only = { "source.organizeImports" } }

		local results = vim.lsp.buf_request_sync(0, "textDocument/codeAction", params, 3000)
		for client_id, res in pairs(results or {}) do
			local client = vim.lsp.get_client_by_id(client_id)
			local encoding = client and client.offset_encoding or "utf-16"
			for _, action in pairs(res.result or {}) do
				if action.edit then
					vim.lsp.util.apply_workspace_edit(action.edit, encoding)
				elseif action.command then
					client:exec_cmd(action.command, { bufnr = 0 })
				end
			end
		end
	end,
})

-- LSP: highlight references on CursorHold, clear on CursorMoved
vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		-- <Esc> 关掉悬浮窗（hover / signature / 诊断浮窗），顺带清搜索高亮。
		-- 仅在该 buffer 生效：非 LSP buffer 的 <Esc> 保持默认。
		vim.keymap.set("n", "<Esc>", function()
			pcall(function() require("noice").cmd("dismiss") end)
			for _, win in ipairs(vim.api.nvim_list_wins()) do
				if vim.api.nvim_win_get_config(win).relative ~= "" then
					pcall(vim.api.nvim_win_close, win, true)
				end
			end
			pcall(vim.cmd, "nohlsearch")
		end, { buffer = args.buf, desc = "Close floats" })

		local client = vim.lsp.get_client_by_id(args.data.client_id)
		if client and client.server_capabilities.documentHighlightProvider then
			local grp = vim.api.nvim_create_augroup("lsp_document_highlight_" .. args.buf, { clear = true })
			vim.api.nvim_create_autocmd("CursorHold", {
				buffer = args.buf,
				group = grp,
				callback = function()
					vim.lsp.buf.document_highlight()
				end,
			})
			vim.api.nvim_create_autocmd("CursorMoved", {
				buffer = args.buf,
				group = grp,
				callback = function()
					vim.lsp.buf.clear_references()
				end,
			})
		end
	end,
})

-- 外部改动的文件自动重读：autoread 只声明偏好，Neovim 不会轮询磁盘，
-- 要在聚焦/进入 buffer 时主动 checktime 比对 mtime。未修改的 buffer 自动重载；
-- 有未保存改动的 buffer 不被覆盖（保持原生冲突提示）。终端/目录/无名 buffer 跳过。
local autoreload_group = vim.api.nvim_create_augroup("user_autoreload", { clear = true })
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "WinEnter" }, {
	group = autoreload_group,
	callback = function()
		if vim.bo.buftype ~= "" or vim.api.nvim_buf_get_name(0) == "" then
			return
		end
		vim.cmd.checktime()
	end,
})
