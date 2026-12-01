-- Completion (replaces deoplete) + snippets (replaces neosnippet).
-- blink.cmp is the current-generation completion engine; it ships prebuilt
-- binaries so no Rust toolchain is required.
return {
  "saghen/blink.cmp",
  version = "*",
  -- friendly-snippets is data, not an engine: blink's own snippet source reads
  -- its vscode-style JSON off the runtimepath, so no LuaSnip in between.
  dependencies = { "rafamadriz/friendly-snippets" },
  event = { "InsertEnter", "CmdlineEnter" },
  opts = {
    -- 'default' is blink's built-in engine on top of vim.snippet — enough for
    -- LSP snippets and friendly-snippets, which is all this config expands.
    snippets = { preset = "default" },
    -- 'default' preset: <C-y> accept, <C-n>/<C-p> or arrows to select,
    -- <C-space> open/docs, <Tab>/<S-Tab> to jump snippet placeholders.
    keymap = {
      preset = "default",
      -- keep your old <C-k> expand-or-jump muscle memory
      ["<C-k>"] = { "snippet_forward", "fallback" },
      ["<C-j>"] = { "snippet_backward", "fallback" },
    },
    appearance = { nerd_font_variant = "mono" },
    sources = {
      default = { "lsp", "path", "snippets", "buffer" },
    },
    completion = {
      documentation = { auto_show = true },
    },
  },
}
