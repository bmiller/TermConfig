-- Run script: type a shell script's path into the focused pane and press
-- Enter, as if you had typed it yourself. The script runs in that pane's
-- shell, in its current folder, and its output stays in the pane.
--
-- Template: copy this file, set SCRIPT, NAME, TITLE, and the key binding, then
-- add require("<file name without .lua>") to init.lua.
--
--     rex do run_script

local h = require("helpers")

-- The script to run. Use a full path; ~ is not expanded here. It must be
-- executable (chmod +x), or set SCRIPT to e.g. "zsh /path/to/script.sh".
local SCRIPT = "Utilities/swaggen/rungenerator.sh"

local NAME = "run_swaggen"
local TITLE = "Run Swaggen"

local fail = h.failer(NAME)

-- quote wraps s in single quotes for the shell, so spaces are safe.
local function quote(s)
  return "'" .. s:gsub("'", "'\\''") .. "'"
end

-- focused returns the session and block of the focused pane.
local function focused(ctx)
  if ctx.session_id and ctx.block_id then return ctx.session_id, ctx.block_id end
  local view, err = rex.session.view{}
  if view == nil then fail(err) end
  for _, w in ipairs(view.windows) do
    if w.window_id == view.active_window_id and w.focused_block_id then
      return view.session_id, w.focused_block_id
    end
  end
  fail("there is no focused pane")
end

-- send sends one input event to a block.
local function send(session_id, block_id, type, payload)
  local _, err = rex.call("block.event", {
    session_id = session_id,
    block_id = block_id,
    event = { type = type, payload = payload },
  })
  if err ~= nil then fail(err) end
end

rex.action{
  name = NAME,
  title = TITLE,
  description = "Run " .. h.short(SCRIPT) .. " in the focused pane",
  category = "Scripts",
  keywords = "script shell run",
  run = function(ctx, args)
    local session_id, block_id = focused(ctx)
    -- This types into whatever is in the pane. If an editor or other program
    -- is running there, it gets the text instead of the shell.
    send(session_id, block_id, "paste", { text = quote(SCRIPT) })
    send(session_id, block_id, "key", { key = "enter", action = "press" })
    return SCRIPT
  end,
}
