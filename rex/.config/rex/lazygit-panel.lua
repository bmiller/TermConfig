-- Lazygit panel: open lazygit for the folder of the focused pane, either in a
-- floating pane or in a side panel on the right of the window.
--
--     rex do lazygit_float
--     rex do lazygit_side

local h = require("helpers")
local fail = h.failer("lazygit-panel")

rex.action{
  name = "lazygit_float",
  title = "Open Lazygit in Floating Pane",
  description = "Open lazygit for the folder of the focused pane in a floating pane",
  category = "Git",
  keywords = "git",
  run = function(ctx, args)
    local dir, err = h.pane_dir()
    if dir == nil then fail(err) end
    local _, err = rex.session.new_layer{
      bounds = { 0.05, 0.05, 0.9, 0.9 },
      focus = true,
      layout = h.shell(dir, { "lazygit" }),
    }
    if err ~= nil then fail(err) end
  end,
}

-- Side panel width in columns, like herdr-lazygit's SIDEBAR_COLS. It is kept
-- between MIN_COLS and MAX_COLS, and leaves at least MIN_COLS for the rest of
-- the window.
local SIDE_COLS = 50
local MIN_COLS, MAX_COLS = 20, 500
local SIDE_LABEL = "lazygit"

-- leaves returns the block nodes under a layout node, left to right.
local function leaves(node, out)
  out = out or {}
  if node.block_id then
    out[#out + 1] = node
  elseif node.split then
    leaves(node.split.before, out)
    leaves(node.split.after, out)
  end
  return out
end

local function find(list, pred)
  for _, v in ipairs(list or {}) do
    if pred(v) then return v end
  end
end

-- HOLD_RATIO is a script for rex do. For two seconds it puts the split between
-- blocks before and after back at ratio whenever the split has moved.
local HOLD_RATIO = [[
local a = rex.args
local function current()
  local v = rex.session.view{ session_id = a.session }
  if v == nil then return nil end
  local function walk(n)
    if n == nil or n.split == nil then return nil end
    if n.split.after.block_id == a.after then return n.split.ratio end
    return walk(n.split.before) or walk(n.split.after)
  end
  for _, w in ipairs(v.windows or {}) do
    for _, l in ipairs(w.layers or {}) do
      local r = walk(l.layout)
      if r ~= nil then return r end
    end
  end
end
for _ = 1, 20 do
  local r = current()
  if r == nil then return end -- the panel is gone
  if math.abs(r - a.ratio) > 0.001 then
    rex.call("session.resize_pane", {
      session_id = a.session, direction = "horizontal",
      before_block_id = a.before, after_block_id = a.after, ratio = a.ratio,
    })
  end
  rex.sleep(0.1)
end
]]

-- Open lazygit in a panel on the right of the window. Like herdr-lazygit,
-- pressing it again focuses the panel, and pressing it in the panel closes it.
rex.action{
  name = "lazygit_side",
  title = "Open Lazygit in Side Panel",
  description = "Open lazygit for the folder of the focused pane in a panel on the right",
  category = "Git",
  keywords = "git",
  run = function(ctx, args)
    local view, err = rex.session.view{}
    if view == nil then fail(err) end
    local win = find(view.windows, function(w) return w.window_id == view.active_window_id end)
    if win == nil then fail("there is no active window") end
    local layer = find(win.layers, function(l) return l.kind == "tiled" end)
    if layer == nil then fail("the window has no tiled layout") end

    -- Toggle: focus an open panel, or close it if it already has focus.
    local open = find(layer.blocks, function(b) return b.label == SIDE_LABEL end)
    if open ~= nil then
      if win.focused_block_id == open.block_id then
        _, err = rex.call("block.close", { session_id = view.session_id, block_id = open.block_id })
      else
        _, err = rex.session.focus_block{ block_id = open.block_id }
      end
      if err ~= nil then fail(err) end
      return
    end

    local dir
    dir, err = h.pane_dir()
    if dir == nil then fail(err) end

    -- Work out the window's width in columns from one pane's size and the
    -- share of the window it covers.
    local node = leaves(layer.layout)[1]
    local size
    size, err = rex.block.call(h.TERMINAL, "size", { block_id = node.block_id })
    if size == nil then fail(err) end
    local total = size.columns / node.rect[3]

    local cols = math.max(MIN_COLS, math.min(MAX_COLS, SIDE_COLS))
    cols = math.min(cols, total - MIN_COLS)
    local ratio = 1 - cols / total
    if cols < 1 then ratio = 0.5 end -- too narrow to keep both minimums

    local root = layer.layout.split and layer.layout.split.split_id or layer.layout.block_id
    local made
    made, err = rex.session.new_split{
      anchor_id = root,
      direction = "horizontal",
      side = "after",
      ratio = ratio,
      focus = true,
      layout = rex.layout.block{
        flavor = h.SHELL,
        label = SIDE_LABEL,
        options = { cwd = dir, command = { "lazygit" } },
      },
    }
    if err ~= nil then fail(err) end

    -- Rex drops the split's ratio and goes back to 0.5 just after the action
    -- returns, when the app takes over the new block. A resize after that
    -- sticks, but an action can't wait, so a detached script holds the ratio.
    _, err = rex.exec.start({
      -- -s attaches the script to the session; without it, it can't see the
      -- session's windows.
      h.REX, "-s", view.session_id, "do", "-e", HOLD_RATIO,
      "session=" .. view.session_id,
      "before=" .. node.block_id,
      "after=" .. made.block_ids[1],
      "ratio=" .. ratio,
    }, { detach = true })
    if err ~= nil then fail(err) end
  end,
}
