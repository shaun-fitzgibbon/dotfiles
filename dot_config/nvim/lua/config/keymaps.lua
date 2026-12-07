-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
if vim.env.REX_BLOCK and vim.env.REX_BLOCK ~= "" and (not vim.env.TMUX or vim.env.TMUX == "") then
  local navigator = require("rex-navigator")
  -- Some Rex builds export only the pane ID. Resolve its session for the plugin.
  if not vim.env.REX_SESSION or vim.env.REX_SESSION == "" then
    local command = { navigator.executable(), "--autostart=false", "whoami", "--json" }
    local ok, identity = pcall(function()
      local result = vim.system(command, { text = true }):wait(1000)
      if result.code == 0 then
        return vim.json.decode(result.stdout)
      end
    end)
    if ok and identity and identity.block_id == vim.env.REX_BLOCK then
      vim.env.REX_SESSION = identity.session_id
    end
  end
  navigator.setup()
end
