-- 片段内容库：纯 json 文件，实现由 Neovim 内置的 vim.snippet 提供（blink 的 snippets source 走它）。
-- blink 默认会扫描 runtimepath 里路径匹配 friendly.snippets 的目录，装完即用，无需再配置。
vim.pack.add({ { src = "https://github.com/rafamadriz/friendly-snippets", name = "friendly-snippets" } })
