local prefix = "ctrl+b>"

-- Migrated from Herdr (~/.config/herdr/config.toml)
rex.bind("ctrl+shift+k", "session.previous")
rex.bind("ctrl+shift+j", "session.next")
rex.bind("ctrl+shift+[", "client.tab.previous")
rex.bind("ctrl+shift+]", "client.tab.next")

require("lazygit-panel")
require("open-in-xcode")
require("swaggen")

local h = require("helpers")
local wt = require("rex-worktrunk").setup{ base = "@", group = "tab", remotes = true }

local has_ship_it = pcall(require, "ship-it")

-- Worktrees: worktrunk's herdr plugin inside herdr, rex-worktrunk elsewhere.
rex.action{
  name = "worktree_any",
  title = "Worktree: switch / create… (herdr-aware)",
  description = "Pick or create a worktree; uses worktrunk's herdr plugin when herdr is focused",
  category = "Worktree",
  keywords = "git worktree branch worktrunk wt herdr",
  run = h.herdr_or("worktrunk", "open-current", wt.open),
}

rex.action{
  name = "worktree_remove_any",
  title = "Worktree: remove… (herdr-aware)",
  description = "Remove a worktree; uses worktrunk's herdr plugin when herdr is focused",
  category = "Worktree",
  keywords = "git worktree delete remove worktrunk wt herdr",
  run = h.herdr_or("worktrunk", "remove", wt.open_remove),
}

rex.bind(prefix .. "c", "worktree_any")
rex.bind(prefix .. "d", "worktree_remove_any")
rex.bind(prefix .. "r", "run_swaggen")
rex.bind(prefix .. "g", "lazygit_float")
rex.bind(prefix .. "shift+g", "lazygit_side")
rex.bind(prefix .. "o", "open_in_xcode")

if has_ship_it then
  rex.bind(prefix .. "shift+s", "ship_it")
end