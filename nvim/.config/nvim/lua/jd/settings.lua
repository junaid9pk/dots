local M = {
    vue_typescript_plugin_path = "",
    typescript_path = "",
    -- Per-machine opt-out lists (override in gitignored lua/local_settings.lua)
    disabled_mason_tools = {},
    disabled_lsp_servers = {},
}

local ok, local_settings = pcall(require, "local_settings")
if ok and type(local_settings) == "table" then
    for k, v in pairs(local_settings) do
        M[k] = v
    end
end

return M
