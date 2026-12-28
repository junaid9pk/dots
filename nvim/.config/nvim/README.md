# nvimconf

## Per-machine overrides

Copy [`lua/local_settings.lua.example`](lua/local_settings.lua.example) to `lua/local_settings.lua` (gitignored) to set machine-specific paths or disable Mason tools / LSP servers:

```bash
cp ~/.config/nvim/lua/local_settings.lua.example ~/.config/nvim/lua/local_settings.lua
```

- `disabled_mason_tools` — Mason package names to skip in `lua/jd/plugins/mason.lua`
- `disabled_lsp_servers` — LSP server names to skip in `lua/jd/plugins/lsp.lua`
- `vue_typescript_plugin_path` / `typescript_path` — local paths for `ts_ls` / `vue_ls`
