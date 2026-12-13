-- Open in Xcode: open the .xcodeproj in the focused pane's folder. If that
-- folder has none, look in the top folder of its repository.
--
--     rex do open_in_xcode

local h = require("helpers")
local fail = h.failer("open-in-xcode")

-- pane_dir returns the folder of the focused pane.
local function pane_dir()
  local dir, err = h.pane_dir()
  if dir == nil then fail(err) end
  return dir
end

-- project_dir returns the top folder of the repository that holds dir, or nil.
local function project_dir(dir)
  local top = h.git(dir, "rev-parse", "--show-toplevel")
  if top ~= nil then return (top:gsub("%s+$", "")) end
  return nil
end

-- xcodeproj returns the .xcodeproj directly inside dir, or nil. With more
-- than one, it returns the first by name.
local function xcodeproj(dir)
  local r = rex.exec({ "find", dir, "-maxdepth", "1", "-name", "*.xcodeproj" })
  if r == nil or not r.ok then return nil end
  local found = {}
  for line in r.stdout:gmatch("[^\n]+") do found[#found + 1] = line end
  table.sort(found)
  return found[1]
end

rex.action{
  name = "open_in_xcode",
  title = "Open in Xcode",
  description = "Open the .xcodeproj of the focused pane's folder in Xcode",
  category = "Editor",
  keywords = "editor ide xcode xcodeproj project",
  run = function(ctx, args)
    local dir = pane_dir()
    local proj = xcodeproj(dir)
    if proj == nil then
      local top = project_dir(dir)
      if top ~= nil and top ~= dir then proj = xcodeproj(top) end
    end
    if proj == nil then fail("no .xcodeproj in " .. h.short(dir)) end
    local r, err = rex.exec({ "open", proj })
    if r == nil then fail(err) end
    if not r.ok then fail(r.stderr) end
    return proj
  end,
}
