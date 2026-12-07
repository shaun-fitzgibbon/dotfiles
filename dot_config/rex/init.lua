-- tmux prefix and pane controls from ~/.config/tmux/tmux.conf.
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })
rex.bind("ctrl+a>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+a>shift+-", "pane.split", { direction = "down" })
rex.bind("ctrl+a>z", "pane.zoom")
rex.bind("ctrl+a>o", "pane.focus_next")
rex.bind("ctrl+a>shift+1", "pane.move_to_new_tab")

local resize_keys = { h = "left", j = "down", k = "up", l = "right" }
for key, direction in pairs(resize_keys) do
  rex.bind("ctrl+a>" .. key, "pane.resize", { direction = direction, amount = 5 })
  rex.bind("ctrl+a>" .. direction, "pane.focus", { direction = direction })
  rex.bind("ctrl+a>alt+" .. direction, "pane.resize", { direction = direction, amount = 5 })
end

-- tmux windows are Rex tabs. Both are numbered from 1 in this setup.
rex.bind("ctrl+a>c", "client.tab.new")
rex.bind("ctrl+a>n", "client.tab.next")
rex.bind("ctrl+a>ctrl+n", "client.tab.next")
rex.bind("ctrl+a>p", "client.tab.previous")
rex.bind("ctrl+a>ctrl+p", "client.tab.previous")
rex.bind("ctrl+a>,", "client.tab.rename")
for index = 1, 9 do
  rex.bind("ctrl+a>" .. index, "client.tab.goto", { index = index })
end

rex.bind("ctrl+a>s", "session.switch")
rex.bind("ctrl+a>shift+4", "session.rename")
rex.bind("ctrl+a>[", "pane.copy_mode.enter")
rex.bind("ctrl+a>]", "pane.paste")
rex.bind("ctrl+a>r", "client.config.reload")

rex.action{
  name = "confirm_pane_close",
  title = "Close Pane…",
  run = function(ctx)
    if not ctx.session_id or not ctx.block_id then return end
    local choice = rex.ui.pick{
      title = "Close the focused pane?",
      items = { "Cancel", "Close pane" },
    }
    if choice ~= "Close pane" then return end
    local _, err = rex.call("block.close", {
      session_id = ctx.session_id,
      block_id = ctx.block_id,
      undoable_for_secs = 60,
    })
    if err then error(err, 0) end
  end,
}
rex.bind("ctrl+a>x", "confirm_pane_close")

-- Ctrl+H/J/K/L moves through Neovim splits before crossing into Rex panes.
local nvim_data = (os.getenv("XDG_DATA_HOME") or (os.getenv("HOME") .. "/.local/share")) .. "/nvim"
local ok, err = pcall(function()
  dofile(nvim_data .. "/lazy/rex-navigator.nvim/rex/navigator.lua").setup()
end)
if not ok then
  rex.log("warn", "rex-navigator not loaded: " .. tostring(err))
end
