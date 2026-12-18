rex.action{
  name  = "then_normal",
  title = "Run an action and return to normal mode",
  args  = { action = "string", args = "object?" },
  run   = function(ctx, args)
    rex.client.queue(args.action, args.args or {})
    rex.client.queue("client.mode.exit_all")
  end,
}

rex.mode("tmux", { exclusive = true })
rex.bind("ctrl+a", "client.mode.enter", { name = "tmux" })
rex.bind("tmux/ctrl+a", "then_normal", { action = "pane.send_key", args = { key = "ctrl+a" } })

rex.bind("ctrl+v", "pane.paste")
rex.bind("ctrl+backspace", "pane.send_key", { key = "ctrl+w" })

rex.bind("alt+f", "pane.minimize_floating")
rex.bind("tmux/alt+f", "pane.minimize_floating")

rex.bind("tmux/x", "then_normal", { action = "pane.close" })
rex.bind("tmux/shift+5", "then_normal", { action = "pane.split", args = { direction = "right" } })
rex.bind("tmux/shift+'", "then_normal", { action = "pane.split", args = { direction = "down" } })
rex.bind("tmux/z", "then_normal", { action = "pane.zoom" })

rex.bind("tmux/c", "then_normal", { action = "client.tab.new" })
rex.bind("tmux/p", "then_normal", { action = "client.tab.previous" })
rex.bind("tmux/n", "then_normal", { action = "client.tab.next" })
rex.bind("tmux/shift+,", "then_normal", { action = "client.tab.move", args = { direction = "backward" } })
rex.bind("tmux/shift+.", "then_normal", { action = "client.tab.move", args = { direction = "forward" } })

rex.bind("tmux/left", "pane.resize", { direction = "left" })
rex.bind("tmux/right", "pane.resize", { direction = "right" })
rex.bind("tmux/down", "pane.resize", { direction = "down" })
rex.bind("tmux/up", "pane.resize", { direction = "up" })

local plugin = os.getenv("HOME") .. "/.local/share/nvim/plugged/smart-splits-backend-rex"
dofile(plugin .. "/rex/lua/smart-splits-rex/init.lua").setup({})

for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.bind("ctrl+" .. key, "smart_splits_focus", {
    direction = direction,
    key = "ctrl+" .. key,
  })
  rex.bind("tmux/ctrl+" .. key, "pane.focus", { direction = direction })
end
