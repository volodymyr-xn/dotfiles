require("mason").setup()
require("mason-lspconfig").setup({
  -- A list of servers to automatically install if they're not already installed. Example: { "rust_analyzer@nightly", "lua_ls" }
  -- This setting has no relation with the `automatic_installation` setting.
  -- ensure_installed = { "lua_ls", "ts_ls", "cssls", "herb_ls", "tailwindcss"},
  -- ensure_installed = { "lua_ls", "ts_ls", "cssls", "herb_ls", "tailwindcss", "ruby_lsp"},
  ensure_installed = { "ts_ls", "cssls", "herb_ls", "lua_ls"},
  -- Whether servers that are set up (via lspconfig) should be automatically installed if they're not already installed.
  automatic_installation = false
})

local capabilities = require("cmp_nvim_lsp").default_capabilities()

-- See `:help vim.lsp.*` for documentation on any of the below functions
local bufopts = { noremap=true, silent=true, buffer=bufnr }
-- Some help hints about method and classes in popup window
-- Works well for Ruby and Rails standard library, also for gems
vim.keymap.set('n', 'go', vim.lsp.buf.hover, vim.tbl_extend('force', bufopts, { desc = "LSP hover" }))

-- Format by null_ls
vim.keymap.set('n', '<Leader>=', vim.lsp.buf.format, vim.tbl_extend('force', bufopts, { desc = "Format buffer" }))

-- Go to definition. Works, but not works initialy when LSP client is not attached
-- REALLY COOL!!!
-- upd 2026: not really cool
vim.keymap.set('n', 'gd', vim.lsp.buf.definition, vim.tbl_extend('force', bufopts, { desc = "Go to definition" }))

-- -- Find references of variable/constant/class/method accross files
-- -- REALLY COOL!!!
vim.keymap.set('n', 'gr', vim.lsp.buf.references, vim.tbl_extend('force', bufopts, { desc = "Find references" }))

-- -- Rename method/variable/constant accross files
-- -- REALLY COOL!!!
vim.keymap.set('n', 'gb', vim.lsp.buf.rename, vim.tbl_extend('force', bufopts, { desc = "Rename symbol" }))

-- LSP code actions
vim.keymap.set('n', 'ga', vim.lsp.buf.code_action, { desc = "Code actions" })

-- Mappings.
-- See `:help vim.diagnostic.*` for documentation on any of the below functions
-- Use an on_attach function to only map the following keys
-- after the language server attaches to the current buffer
local on_attach = function(client, bufnr)
  -- vim.lsp.codelens.refresh()
end

-- Initial refresh codelens
-- vim.api.nvim_create_autocmd('User', {
--     pattern = 'LspAttached',
--     once = true,
--     callback = vim.lsp.codelens.refresh,
-- })

local lsp_flags = {
  -- Coalesce `didChange` notifications so the server doesn't process every
  -- keystroke; trades a bit of diagnostic freshness for typing responsiveness.
  debounce_text_changes = 250,
}

-- Strips lua_ls's formatting capability before anything can use it. `<Leader>=`
-- above is vim.lsp.buf.format, and lua_ls formats through EmmyLuaCodeStyle,
-- which realigns assignments and collapses the blank-line grouping used
-- throughout this config. Conform owns formatting for the filetypes that have
-- a formatter; Lua deliberately has none.
local function on_lua_ls_attach(client, bufnr)
  client.server_capabilities.documentFormattingProvider = false
  client.server_capabilities.documentRangeFormattingProvider = false

  on_attach(client, bufnr)
end

-- Workspace libraries (the Neovim runtime, this config's own `lua/` tree, and
-- installed plugin sources) are supplied by lazydev.nvim, which answers
-- lua_ls's workspace-configuration request per `require` actually seen in the
-- buffer. That replaces the old `workspace.library` list and makes
-- `diagnostics.globals = { "vim" }` unnecessary.
vim.lsp.config('lua_ls', {
  on_attach = on_lua_ls_attach,
  flags = lsp_flags,
  capabilities = capabilities,
  settings = {
    Lua = {
      telemetry = { enable = false },
      completion = { callSnippet = "Replace" },
    }
  }
})

-- Tailwind v4 at-rules (@apply, @source, @plugin, @custom-variant) are unknown
-- to vscode-css-language-server, so its unknownAtRules lint is disabled.
local css_lint_settings = {
  validate = true,
  lint = { unknownAtRules = "ignore" }
}

vim.lsp.config('cssls', {
  on_attach = on_attach,
  flags = lsp_flags,
  capabilities = capabilities,
  settings = {
    css = css_lint_settings,
    scss = css_lint_settings,
    less = css_lint_settings
  }
})

vim.lsp.config('ts_ls', {
  on_attach = on_attach,
  flags = lsp_flags,
  capabilities = capabilities
})

-- sourcekit-lsp ships with Xcode / the Swift toolchain (`/usr/bin/sourcekit-lsp` is the
-- CLT shim), so mason must not try to manage it — it is deliberately absent from
-- ensure_installed above.
-- `filetypes` narrows lspconfig's default (which also claims c/cpp): sourcekit's last-resort
-- root marker is `.git`, so on the default list it would attach to every C file in any repo.
vim.lsp.config('sourcekit', {
  on_attach = on_attach,
  flags = lsp_flags,
  capabilities = capabilities,
  filetypes = { 'swift', 'objc', 'objcpp' }
})

-- `templ lsp` (from `go install github.com/a-h/templ/cmd/templ@latest`)
-- proxies Go expressions to gopls, so gopls must be on PATH as well. Not
-- managed by mason, to stay in lockstep with the projekt's templ version.
vim.lsp.config('templ', {
  on_attach = on_attach,
  flags = lsp_flags,
  capabilities = capabilities
})

-- lspconfig.emmet_language_server.setup({
--   filetypes = { "eruby", "html" },
--   -- Read more about this options in the [vscode docs](https://code.visualstudio.com/docs/editor/emmet#_emmet-configuration).
--   -- **Note:** only the options listed in the table are supported.
--   init_options = {
--     --- @type string[]
--     excludeLanguages = {},
--     --- @type string[]
--     extensionsPath = {},
--     --- @type table<string, any> [Emmet Docs](https://docs.emmet.io/customization/preferences/)
--     preferences = {},
--     --- @type boolean Defaults to `true`
--     showAbbreviationSuggestions = true,
--     --- @type "always" | "never" Defaults to `"always"`
--     showExpandedAbbreviation = "always",
--     --- @type boolean Defaults to `false`
--     showSuggestionsAsSnippets = false,
--     --- @type table<string, any> [Emmet Docs](https://docs.emmet.io/customization/syntax-profiles/)
--     syntaxProfiles = {},
--     --- @type table<string, string> [Emmet Docs](https://docs.emmet.io/customization/snippets/#variables)
--     variables = {},
--   },
-- })


-- function configureSolargraph()
--   print("Using Solargraph LSP")
--
--   vim.lsp.config('solargraph', {
--     -- Using YJIT with lsp can make 100% CPU usage
--     -- cmd = {'env', 'RUBY_YJIT_ENABLE=1', 'solargraph', 'stdio' },
--     on_attach = on_attach,
--     flags = lsp_flags,
--     capabilities = capabilities,
--     filetypes = { 'ruby', 'eruby'},
--     -- Disable built in Solargraph Rubocop diagnostics
--     -- Use linter instead
--     settings = {
--       solargraph = {
--         diagnostics = false
--       }
--     },
--     -- useBundler = true
--   })
-- end

-- lspconfig['rubocop'].setup({
--   -- Using YJIT with lsp can make 100% CPU usage
--   -- cmd = { 'env', 'RUBY_YJIT_ENABLE=1', 'bundle', 'exec', 'rubocop', '--lsp' },
--   flags = lsp_flags,
--   capabilities = capabilities,
-- })


-- function configureRubyLSP()
--   print("Using ruby_lsp LSP")
--
--   vim.lsp.config('ruby_lsp', {
--   -- Using YJIT with lsp can make 100% CPU usage
--     -- cmd = {'env', 'RUBY_YJIT_ENABLE=1', 'ruby-lsp' },
--     flags = lsp_flags,
--     capabilities = capabilities,
--     -- filetypes = { 'ruby'},
--     filetypes = { 'ruby', 'eruby'},
--     init_options = {
--       enabledFeatures = {
--         -- Disable LSP highlight of code
--         -- "semanticHighlighting",
--         -- "diagnostics",
--         "documentSymbol",
--         "documentLink",
--         "hover",
--         "foldingRange",
--         "selectionRange",
--         "formatting",
--         "onTypeFormatting",
--         "diagnostic",
--         "codeAction",
--         "codeActions",
--         "codeActionResolve",
--         "documentHighlight",
--         "inlayHint",
--         "completion",
--         "codeLens",
--         "definition",
--         "references",
--         "workspaceSymbol",
--         "signatureHelp",
--       }
--     },
--   })
-- end

-- local ruby_major_version, ruby_minor_version = readRubyVersion()
-- if (ruby_major_version > 3 and ruby_minor_version > 4) then
--   configureRubyLSP()
-- else
--   configureSolargraph()
-- end

-- vim.lsp.config('tailwindcss', {})

-- lspconfig['html'].setup{
--   on_attach = on_attach,
--   flags = lsp_flags,
--   capabilities = capabilities,
--   diagnostics = true,
--   filetypes = { 'html', 'eruby'},
-- }

-- Deprecated
-- require('lspconfig').herb_ls.setup()
-- vim.lsp.config('herb_ls', {})

-- vim.lsp.enable("solargraph")
vim.lsp.enable("ts_ls")
vim.lsp.enable("cssls")
vim.lsp.enable("herb_ls")
-- Disabled: lua-language-server's memory footprint is too high
-- vim.lsp.enable("lua_ls")
vim.lsp.enable("sourcekit")
vim.lsp.enable("templ")


---------------------------------
-- Floating diagnostics message
---------------------------------
local sev = vim.diagnostic.severity
vim.diagnostic.config({
  float = { source = "always" },
  virtual_text = { source = "always" },
  update_in_insert = false,
  severity_sort = true,
  signs = {
    text = {
      [sev.ERROR] = "⛔",
      [sev.WARN]  = "⚠️",
      [sev.HINT]  = "💡",
      [sev.INFO]  = "⚠️",
    },
  },
})

