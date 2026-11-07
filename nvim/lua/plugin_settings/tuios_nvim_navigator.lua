local tuios_nvim_navigator = require("tuios-nvim-navigator")

-- The keys must match terminal_focus_* in tuios/config.toml, or the hand-off
-- at a split edge never fires. Terminal mode is covered here because
-- keymappings/terminal.lua skips its tmux maps inside tuios.
tuios_nvim_navigator.setup({
  keymaps = {
    left = "<C-h>",
    down = "<C-j>",
    up = "<C-k>",
    right = "<C-l>",
  },
  modes = { "n", "t" },
})
