return {
    "WhoIsSethDaniel/mason-tool-installer",
    dependencies = {
        "williamboman/mason.nvim",
    },
    config = function()
        require("mason").setup({
            ui = {
                icons = {
                    package_installed = "✓",
                    package_pending = "➜",
                    package_uninstalled = "✗"
                }
            }
        })

        local SETTINGS = require("jd.settings")

        local disabled = {}
        for _, name in ipairs(SETTINGS.disabled_mason_tools or {}) do
            disabled[name] = true
        end

        local all_tools = {
            -- LSP Servers
            "typescript-language-server",
            "vue-language-server",
            "css-lsp",
            "tailwindcss-language-server",
            "emmet-language-server",
            -- Pin v1.39.15 until mason-registry updates v2.0.0 asset filenames (dropped -net6.0 suffix)
            { "omnisharp", version = "v1.39.15" },
            "intelephense",
            "lua-language-server",
            "clangd",
            "python-lsp-server",
            "gopls",

            -- Formatters/Linters/DAPs
            "prettier",   -- JS/TS formatter
            "stylua",     -- Lua formatter
            "eslint_d",   -- JS/TS linter
            "phpcs",      -- PHP CodeSniffer
            "tlint",      -- PHP Tlint
            "phpstan",    -- PHP Static Analysis
            "pylint",     -- Python linter
            "clang-format",-- C/C++ formatter
            "goimports",  -- Go imports formatter
            "gofumpt",    -- Go formatter
            "golangci-lint",-- Go linter
            "delve",      -- Go debugger
        }

        local ensure_installed = vim.tbl_filter(function(entry)
            local name = type(entry) == "table" and entry[1] or entry
            return not disabled[name]
        end, all_tools)

        require("mason-tool-installer").setup {
            ensure_installed = ensure_installed,
            auto_update = false,
            run_on_start = true,
        }
    end
}
