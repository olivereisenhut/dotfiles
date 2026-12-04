-- Migrated from ~/.tmux.conf (prefix ctrl+b)
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- vim pane navigation
rex.bind("ctrl+b>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+b>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+b>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+b>l", "pane.focus", { direction = "right" })

-- Sessionizer: pick a project, switch to its session (create if needed)
rex.action{
  name  = "sessionizer",
  title = "Open Project Session…",
  run   = function(ctx, args)
    local home = os.getenv("HOME")
    local r, err = rex.exec({ "find", home .. "/frontify", home .. "/oss", home .. "/bcc", home .. "/learning",
      "-mindepth", "1", "-maxdepth", "1", "-type", "d" })
    if r == nil then error(err, 0) end

    local items = {}
    for dir in (home .. "/dotfiles\n" .. r.stdout):gmatch("[^\n]+") do
      items[#items + 1] = { id = dir, title = dir:match("[^/]+$"), subtitle = dir:gsub("^" .. home, "~"), icon = "folder" }
    end
    table.sort(items, function(a, b) return a.title < b.title end)

    local dir = rex.ui.pick{ title = "Open project", placeholder = "Filter projects", items = items }
    if dir == nil then return end

    local name = dir:match("[^/]+$"):gsub("%.", "_")
    local list, lerr = rex.call("session.list")
    if list == nil then error(lerr, 0) end

    local session_id
    for _, s in ipairs(list.sessions) do
      if s.label == name then session_id = s.session_id break end
    end

    if session_id == nil then
      local s, cerr = rex.call("session.create", {
        label = name,
        initial_windows = { {
          layout = rex.layout.block{ flavor = "com.superlogical.terminal.shell", options = { cwd = dir } },
        } },
      })
      if s == nil then error(cerr, 0) end
      session_id = s.session_id
    end

    rex.client.queue("session.select", { session_id = session_id })
  end,
}

rex.bind("cmd+shift+o", "sessionizer")
