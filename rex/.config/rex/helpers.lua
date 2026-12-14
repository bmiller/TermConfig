-- Helpers that more than one Rex config file uses.

local M = {}

M.home = os.getenv("HOME")
-- The rex command. The Rex server's PATH does not hold it.
M.REX = M.home .. "/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"
-- The block type of a terminal, and the flavor of a shell pane.
M.TERMINAL = "com.superlogical.terminal"
M.SHELL = "com.superlogical.terminal.shell"

-- failer returns a function that stops an action with "<name>: <message>".
function M.failer(name)
  return function(message)
    error(name .. ": " .. tostring(message), 0)
  end
end

-- short writes the home folder at the start of path as ~.
function M.short(path)
  if path:sub(1, #M.home + 1) == M.home .. "/" then return "~" .. path:sub(#M.home + 1) end
  return path
end

-- git runs git in dir and returns what it printed, or nil and git's message.
-- Arguments go as a list, never through a shell, so no quoting is needed.
function M.git(dir, ...)
  local r, err = rex.exec({ "git", "-C", dir, ... })
  if r == nil then return nil, err end
  if not r.ok then return nil, r.stderr end
  return r.stdout
end

-- url_path returns the path of a terminal's folder URL, file://<host>/<path>
-- with %XX escapes, or nil.
function M.url_path(url)
  local dir = url and url:match("^file://[^/]*(/.*)$")
  return dir and (dir:gsub("%%(%x%x)", function(hex) return string.char(tonumber(hex, 16)) end))
end

-- The herdr command. Like rex, it is not on the Rex server's PATH.
M.HERDR = "/opt/homebrew/bin/herdr"

-- in_herdr reports whether herdr is the program in the foreground of a pane.
-- target is as for pane_dir.
function M.in_herdr(target)
  local p = rex.block.call(M.TERMINAL, "process", target)
  local fg = p and p.foreground
  return fg ~= nil and (fg.name == "herdr" or (fg.argv0 or ""):match("herdr$") ~= nil)
end

-- herdr runs the herdr command and returns its decoded JSON result, or nil
-- and a message. It talks to herdr's default session.
function M.herdr(...)
  local r, err = rex.exec({ M.HERDR, ... })
  if r == nil then return nil, err end
  if not r.ok then return nil, r.stderr end
  local ok, j = pcall(rex.json.decode, r.stdout)
  if not ok or type(j) ~= "table" then return nil, "herdr printed something unexpected" end
  return j.result
end

-- herdr_pane returns herdr's focused pane ({ pane_id, cwd, foreground_cwd,
-- ... }), or nil and a message.
function M.herdr_pane()
  local res, err = M.herdr("pane", "current")
  if res == nil then return nil, err end
  if res.pane == nil then return nil, "herdr has no focused pane" end
  return res.pane
end

-- herdr_action runs a herdr plugin action, as its key binding in herdr would,
-- against herdr's focused workspace and pane. It returns true, or nil and a
-- message. `herdr plugin action list` shows the plugin and action ids.
function M.herdr_action(plugin, action_id)
  local _, err = M.herdr("plugin", "action", "invoke", action_id, "--plugin", plugin)
  if err ~= nil then return nil, err end
  return true
end

-- herdr_or returns a run function for rex.action: when herdr is in the
-- focused pane it runs the herdr plugin action, otherwise it calls
-- fallback(ctx, args), the Rex version.
--
--     run = h.herdr_or("worktrunk", "remove", wt.open_remove),
function M.herdr_or(plugin, action_id, fallback)
  local fail = M.failer("herdr " .. plugin .. "." .. action_id)
  return function(ctx, args)
    if M.in_herdr() then
      local ok, err = M.herdr_action(plugin, action_id)
      if not ok then fail(err) end
      return
    end
    return fallback(ctx, args)
  end
end

-- pane_dir returns the folder of a pane, or nil and a message. target is
-- { block_id = ..., session_id = ... }; without it, the pane is the focused one.
-- When herdr runs in the pane, the folder is that of herdr's focused pane.
function M.pane_dir(target)
  if M.in_herdr(target) then
    local pane, err = M.herdr_pane()
    if pane == nil then return nil, "herdr: " .. tostring(err) end
    local dir = pane.foreground_cwd or pane.cwd
    if dir ~= nil then return dir end
    return nil, "herdr's focused pane has not reported its folder"
  end
  local r, err = rex.block.call(M.TERMINAL, "pwd", target)
  if r == nil then return nil, err end
  -- pwd is a file:// URL (OSC 7), a plain path, or absent if the shell never
  -- reported one.
  local dir = M.url_path(r.pwd) or (r.pwd and r.pwd:match("^/") and r.pwd)
  if dir ~= nil then return dir end
  -- Fall back to the foreground process's actual working directory.
  local p = rex.block.call(M.TERMINAL, "process", target)
  dir = p and p.foreground and p.foreground.cwd
  if dir == nil then return nil, "the focused pane has not reported its folder" end
  return dir
end

-- New worktrees go in <worktrees_dir>/<project>/<branch>.
M.worktrees_dir = M.home .. "/.rex/worktrees"
-- worktree-watch.lua does not ask about a tab whose id is a file in this
-- folder, because the action that closed the tab already asked.
M.closed_dir = M.home .. "/.local/state/rex-worktrees"

-- worktree_of returns the worktree in worktrees_dir that holds dir, or nil.
function M.worktree_of(dir)
  local prefix = M.worktrees_dir .. "/"
  if dir == nil or dir:sub(1, #prefix) ~= prefix then return nil end
  local tree = (dir:sub(#prefix + 1) .. "/"):match("^([^/]+/[^/]+)/")
  return tree and prefix .. tree
end

-- shell returns the layout of a shell pane that starts in cwd. When command
-- is given, the pane runs it instead of an interactive shell.
function M.shell(cwd, command)
  return rex.layout.block{
    flavor = M.SHELL,
    options = { cwd = cwd, command = command },
  }
end

return M