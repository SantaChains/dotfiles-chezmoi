# NVIM

chezmoi-managed Neovim config. Target: `~/.config/nvim`.

Requires Neovim 0.11+ (tested on 0.12.7). Uses built-in `vim.pack` plugin manager.

## Install

```powershell
chezmoi apply
```

First run will auto-install all plugins. Startup log shows `vim.pack: Installing plugins` — wait for it.

## Requirements

- Neovim >= 0.11
- git (clone plugins)
- cmake (optional, only needed to build telescope-fzf-native C binary; if absent the config skips fzf-native and Telescope falls back to its Lua sorter)
- ripgrep (`rg`) — Telescope live_grep backend
- fd — Telescope find_files preferred backend
- A Nerd Font — lualine icons + noice rendering

## Structure

```
nvim/
├── init.lua                       entry point: options, providers off, colorscheme, base options
├── tests/
│   ├── tabout_spec.lua            headless tests for config/tabout.lua
│   └── move_spec.lua              headless tests for config/move.lua
└── lua/
    ├── config/
    │   ├── autocmd.lua            git fetch on VimEnter, cursorline toggle, autosave notifications,
    │   │                          InsertEnter center-cursor, Go organize-imports, LSP highlight
    │   ├── binds.lua              Keymap() helper + all keybindings
    │   ├── hydra.lua              <C-T> tabs hydra + vim.validate compat bridge
    │   ├── move.lua               pure-function right-move clamped at line end
    │   ├── templates.lua          template renderer + per-filetype auto-template autocmd
    │   └── tabout.lua             pure-function Tab skip over closers/commas
    ├── templates/
    │   └── md.lua                 Markdown generic template source
    └── plugins/
        ├── init.lua               auto-loader: walks plugins/**/*.lua (except init.lua itself)
        ├── debug.lua              dap + dapui + dap-virtual-text + nvim-nio, lazy on first keypress
        ├── completion/
        │   ├── lspconfig.lua      vim.lsp.config() servers, blink.cmp, lazydev on FileType=lua
        │   ├── conform.lua        formatters_by_ft, format_on_save, diagnostic virtual_text
        │   ├── snippets.lua       friendly-snippets for built-in vim.snippet
        │   └── treesitter.lua     highlight + indent + installed languages
        ├── ui/
        │   ├── catppuccin.lua     catppuccin mocha + transparent + vimade fade
        │   ├── colorizer.lua      #hex / rgb() / hsl() live color highlight
        │   ├── lualine.lua        mode + macro indicator + branch/diagnostics + ctime
        │   ├── noice.lua          cmdline view + notify + mini view
        │   └── incline.lua        per-window floating filename bar
        └── utils/
            ├── telescope.lua       fuzzy finder + fzf-native(cmake cond) + ui-select, lazy on first key
            ├── mini.lua           pairs, ai, cursorword, indentscope, trailspace, files, sessions,
            │                      surround, move, animate, clue
            └── convenience.lua    auto-save + remember(lastplace) + scrollEOF + undotree + flash
```

## Keybinds

Leader is `<Space>`. Localleader is `,`.

### Navigation

| Bind           | What                                           |
|----------------|------------------------------------------------|
| `<leader>ff`   | Telescope find_files (hidden)                  |
| `<leader>fg`   | Telescope live_grep (hidden)                   |
| `<leader>fb`   | Telescope buffers                              |
| `<space>fn`    | mini.files explorer at current file's dir      |
| `<space>fs`    | mini.sessions: pick session to restore         |
| `<space>fd`    | mini.sessions: pick session to delete           |
| `<leader>sb`   | Telescope current_buffer_fuzzy_find (top-down) |
| `<leader>cx`   | Telescope diagnostics (workspace)               |
| `H` / `L`      | Previous / next buffer                         |
| `<C-T>h/l/j/q` | Tab previous / next / new / close              |
| `<leader>bd`   | Delete buffer (keep window layout)              |

### LSP

| Bind                        | What                        |
|-----------------------------|-----------------------------|
| `K`                         | Hover doc                   |
| `gd`                        | Go to definition            |
| `cr`                        | Telescope references         |
| `gi`                        | Go to implementation        |
| `<leader>D`                 | Telescope type definitions   |
| `<C-j>`                     | Telescope document symbols   |
| `<C-k>`                     | Signature help               |
| `<leader>ca`                | Code action                  |
| `<leader>cf`                | Format buffer (normal/visual)|
| `<leader>cr`                | Rename                      |
| `<leader>cp` / `<leader>cn` | Diagnostic goto next / prev |
| `<leader>d`                 | Diagnostic float             |
| `<leader>nm`                | Insert Markdown template     |

### Templates

轻量模板（仿 Obsidian Templater）：`lua/templates/md.lua` 定义占位符 `{{date}}`
`{{time}}` `{{title}}`，由 `lua/config/templates.lua` 渲染后插入当前 buffer。
新模板在 `lua/templates/` 加文件并登记到 `templates` 表即可；在 `auto_by_ft` 登记
filetype 后，新建空文件会自动套模板（已有内容、已修改的 buffer 不覆盖）。手动入口 `<leader>nm`。

### Flash (no leader)

| Bind        | What                                      |
|-------------|-------------------------------------------|
| `ss`        | Fuzzy jump anywhere (backdrop dimmed)     |
| `sS`        | Treesitter node jump                      |
| `<leader>r` | Remote flash                              |
| `<leader>R` | Treesitter search                         |

### Session

会话存取由 mini.sessions 接管（`.session` in cwd）；remember.nvim 只负责重开文件后恢复光标位置（lastplace），不做会话恢复。

| Bind         | What                                             |
|--------------|--------------------------------------------------|
| `<leader>qj` | Save session + `wqa`                             |
| `<leader>qd` | Delete session + `wqa`                           |
| `<space>fs`  | Pick session to restore                          |
| `<space>fd`  | Pick session to delete                            |

### Terminal

| Bind         | What                         |
|--------------|------------------------------|
| `<leader>tj` | Terminal in new vsplit       |
| `<leader>tk` | Terminal in new tab          |
| `<C-D>`      | Exit terminal mode to normal |

### Edit conveniences

| Bind                                | What                                     |
|-------------------------------------|------------------------------------------|
| `<C-BS>`                            | Delete whole word backward (insert mode) |
| `i` / `a` / `A` / `I` on blank line | Blackhole register then `cc`             |
| `<leader>u`                         | Toggle undotree                          |

### DAP (loaded lazily on first keypress)

| Bind         | What                   |
|--------------|------------------------|
| `<F1>`       | Open REPL              |
| `<F11>`      | Continue               |
| `<F12>`      | Terminate              |
| `<leader>Bb` | Toggle breakpoint      |
| `<leader>Bc` | Conditional breakpoint |
| `<leader>Bl` | Log point              |

## LSP servers configured

via `vim.lsp.config()` / `vim.lsp.enable()`. Each server's `cmd` is gated behind
`vim.fn.executable()`: if the binary is absent, the config stays dormant and no
"is not executable" error fires on opening a matching file (rust_analyzer keeps
its Windows `LspProxy` wrapper). Install servers as needed (npm/cargo/scoop/system package manager):

| Server  | Binary                       | Notes |
|---------|------------------------------|-------|
| lua_ls  | `lua-language-server`        | LuaJIT runtime, callSnippet Replace |
| ts_ls   | `typescript-language-server` | `--stdio` |
| pylsp   | `pylsp`                      | Python |
| cssls   | `cssls`                      | `--stdio` |
| svelte  | `svelte-language-server`     | `--stdio` |
| clangd  | `clangd`                     | C / C++, compile_commands.json |
| rust_analyzer | `rust-analyzer`         | Windows: `LspProxy -- rust-analyzer`; Unix: native |
| gopls   | `gopls`                      | gofumpt on, debounce 150ms |
| golangci_lint_ls | `golangci-lint-langserver` | Go lint |
| yamlls  | `yaml-language-server`       | GitHub workflow schema |
| hls     | `hls` / `haskell-language-server-wrapper` | cabalfmt + ormolu |
| ltex    | `ltex-ls`                    | `missing-fields` disabled |
| emmet_language_server | `emmet-language-server` | `--stdio` |

Current machine has: `rust-analyzer`, `clangd`; the rest are dormant until installed.

## Formatters (conform)

| ft                           | Formatter |
|------------------------------|-----------|
| lua                          | stylua    |
| js/ts/tsx/svelte/html/md/css | prettier  |
| python                       | black     |
| rust                         | rustfmt   |
| c / cpp                      | clang-format (fallback to LSP/clangd) |

`format_on_save = { timeout_ms = 500, lsp_format = "fallback" }`, `undojoin = true`. Manual format: `<leader>cf`.

## Git (mini.diff + mini.git)

- `mini.diff`: per-line add/change/delete hunk signs, debounced on text change. Default mappings: `gh` apply hunk, `gH` reset hunk, `[h`/`[H` previous/first hunk.
- `mini.git`: tracks root/status/HEAD into buffer-local vars; `:Git <cmd>` runs git in the repo root.

## Notes

- Colorscheme: catppuccin mocha, transparent background; a ColorScheme autocmd forces `Normal guibg=NONE` as fallback. vimade fades inactive windows.
- Indent: `tabstop/softtabstop/shiftwidth = 2`, `expandtab = true` (aligned with formatter output).
- Fold: `foldmethod = expr`, `foldexpr = vim.treesitter.foldexpr()`, `foldlevelstart = 99`.
- `signcolumn = yes` to reserve gutter space for hunk/diagnostic signs.
- undodir: `~/.vim/undodir`, auto-created with `mkdir(path, "p")`.
- telescope-fzf-native: built in a `PackChanged` hook; cmake absent → skipped, Telescope falls back to Lua sorter. Build failures raise a WARN notification instead of failing silently.
- `nvim-nio`: transitive dep of dapui 0.7+, included explicitly so `vim.pack` resolves it.
- Blink capabilities are merged into all LSP clients via `vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })`.
- Blink source order: default `lsp, snippets, buffer, path`; `lazydev` registers at top level so its `lazydev.integrations.blink` module resolves during blink init, and attaches to `lua` via `per_filetype` + runtime `add_source_provider`/`add_filetype_source` (no second full `setup`). Signature help enabled (`signature.enabled = true`, doc window off).
- Cmdline keymaps are separate from insert mode: `<CR>` falls back to the native cmdline (runs the command without accepting a completion); `<Tab>`/`<S-Tab>` accept/insert the first item and cycle (`select_next`/`select_prev`), `Up`/`Down` cycle.
- Insert-mode completion keys: `<CR>` accepts the selected item (falls back to a native newline when nothing is visible); `<S-CR>` accepts and moves one char right, clamped at the line end (snippet items keep the snippet engine's cursor); `<C-CR>`/`<C-e>` cancel the completion (hide menu, undo auto_insert preview). `<C-e>` is the reliable fallback for terminals that don't report Ctrl+Enter as a separate key. `<Tab>` chain: `snippet_forward` → `select_next` → tabout; while the menu/ghost text is visible, tabout and the native Tab fallback are blocked so the cursor isn't moved out of a pair while the menu is open. `<S-Tab>` walks snippet placeholders backward then cycles the list.
- `exrc` enabled with `secure = true`: project `.nvim.lua`/`.exrc` runs only after `:trust`; untrusted files are skipped.
- Incline: per-window floating filename bar (icon + name + modified marker), hidden in a single window; complements the global lualine statusline.
- Hydra ships a local `vim.validate` bridge for upstream's deprecated signature; remove once upstream fixes it.
- Treesitter parsers: install on first open of a matching file; the launch path does not download missing parsers synchronously.
