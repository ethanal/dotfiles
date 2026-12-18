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

rex.bind("ctrl+f", "pane.zoom")
rex.bind("ctrl+/", "client.sidebar.toggle")
rex.bind("ctrl+v", "pane.paste")
rex.bind("ctrl+backspace", "pane.send_key", { key = "ctrl+w" })

local function find_window(block_id)
  for _, window in ipairs(rex.session.view().windows) do
    for _, layer in ipairs(window.layers) do
      for _, block in ipairs(layer.blocks) do
        if block.block_id == block_id then return window end
      end
    end
  end
end

rex.action{
  name  = "toggle_floating",
  title = "Toggle all floating panes",
  run   = function(ctx)
    if not ctx.block_id then return end

    local window = find_window(ctx.block_id)
    local layers = window.layers
    if #layers == 1 then
      local process = rex.block.call("com.superlogical.terminal", "process") or {}
      local cwd = (process.foreground and process.foreground.cwd) or (process.child and process.child.cwd)
      assert(rex.session.new_layer({
        window_id = window.window_id,
        bounds = { 0.1, 0.1, 0.8, 0.8 },
        layout = rex.layout.block({
          flavor = "com.superlogical.terminal.shell",
          options = cwd and { cwd = cwd },
        }),
        focus = true,
      }))
      return
    end

    local state = "normal"
    for i = 2, #layers do
      if layers[i].state ~= "minimized" and #layers[1].blocks > 0 then
        state = "minimized"
        break
      end
    end

    for i = 2, #layers do
      assert(rex.session.set_layer_state({
        layer_id = layers[i].layer_id,
        state = state,
        focus = state == "normal" and i == #layers,
      }))
    end
  end,
}

rex.bind("alt+f", "toggle_floating")

rex.bind("tmux/x", "then_normal", { action = "pane.close" })
rex.bind("tmux/shift+5", "then_normal", { action = "pane.split", args = { direction = "right" } })
rex.bind("tmux/shift+'", "then_normal", { action = "pane.split", args = { direction = "down" } })
rex.bind("tmux/z", "then_normal", { action = "pane.zoom" })

rex.bind("tmux/c", "then_normal", { action = "client.tab.new" })
rex.bind("tmux/p", "then_normal", { action = "client.tab.previous" })
rex.bind("tmux/n", "then_normal", { action = "client.tab.next" })
rex.bind("tmux/shift+,", "then_normal", { action = "client.tab.move", args = { direction = "backward" } })
rex.bind("tmux/shift+.", "then_normal", { action = "client.tab.move", args = { direction = "forward" } })

for digit = 0, 9 do
  rex.bind("tmux/" .. digit, "then_normal", { action = "client.tab.goto", args = { index = math.max(1, digit) } })
end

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
