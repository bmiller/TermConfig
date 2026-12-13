local prefix = "ctrl+b>"

-- Migrated from Herdr (~/.config/herdr/config.toml)
rex.bind("ctrl+shift+k", "session.previous")
rex.bind("ctrl+shift+j", "session.next")
rex.bind("ctrl+shift+[", "client.tab.previous")
rex.bind("ctrl+shift+]", "client.tab.next")

require("lazygit-panel")
require("open-in-xcode")
require("swaggen")

local has_ship_it = pcall(require, "ship-it")

require("rex-worktrunk").setup{ base = "@", group = "tab", remotes = true }
rex.bind(prefix .. "c", "worktree")
rex.bind(prefix .. "d", "worktree_remove")
rex.bind(prefix .. "r", "run_swaggen")
rex.bind(prefix .. "g", "lazygit_float")
rex.bind(prefix .. "shift+g", "lazygit_side")
rex.bind(prefix .. "o", "open_in_xcode")
if has_ship_it then
  rex.bind(prefix .. "shift+s", "ship_it")
end