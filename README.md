# vimwok-undo-browser

Inspect and jump to nodes in Neovim’s undotree.

```lua
require("nvim_undo_browser").setup()
```

Call `open()` to show the native picker. The optional `backend = "undotree"` uses undotree and can apply settings with `configure_undotree()`.

<!-- package-keys -->
## Developer profile shortcuts

`<leader>` is Space.

| Key | Mode | Action |
| --- | --- | --- |
| `<leader>eu` | n | Undo history |
<!-- /package-keys -->
