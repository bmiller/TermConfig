#!/bin/sh
# Syncs Rex's app settings and custom themes through the TermConfig repo.
#
# Rex keeps them in ~/Library/Preferences/com.superlogical.rex.plist, mixed
# with per-machine state (window positions, sessions, server routes), and
# macOS replaces symlinked plists. So instead of linking the plist, this
# copies a chosen set of keys to and from ~/.config/rex/app-settings.json,
# which is tracked in the repo.
#
# Usage: rex-settings.sh export   # this Mac's settings -> app-settings.json
#        rex-settings.sh import   # app-settings.json -> this Mac's settings
#
# Quit Rex before importing, or it writes its old settings back on quit.

set -eu

DOMAIN=com.superlogical.rex
JSON="$HOME/.config/rex/app-settings.json"

case "${1:-}" in
  export|import) ;;
  *) echo "Usage: rex-settings.sh export|import" >&2; exit 1 ;;
esac

if [ "$1" = import ] && pgrep -xq Rex; then
  echo "rex-settings: quit Rex first, then re-run: rex-settings.sh import" >&2
  exit 1
fi

# defaults export/import go through cfprefsd, so the cached prefs stay in sync.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
defaults export "$DOMAIN" "$tmp/current.plist" 2>/dev/null || true

python3 -I - "$1" "$JSON" "$tmp/current.plist" "$tmp/new.plist" <<'EOF'
import json, os, plistlib, sys

mode, json_path, current_path, new_path = sys.argv[1:]

# Keys worth sharing between Macs. Everything else in the plist is state or
# machine-specific (network exposure: rex.client.remoteControl,
# rex.server.tailnet-enabled) and is left alone.
KEYS = [
    "Workspace.activityGrouping",
    "Workspace.appIcon",
    "Workspace.appearance",
    "Workspace.customThemes",
    "Workspace.darkThemeID",
    "Workspace.darkUsesExtendedThemePalette",
    "Workspace.interfaceStyle",
    "Workspace.lightThemeID",
    "Workspace.sidebarPosition",
    "Workspace.sidebarShowsActivity",
    "Workspace.tabIconTintMode",
    "Workspace.tabStyle",
    "Workspace.terminalCursorStyle",
    "Workspace.terminalFontPointSize",
    "rex.agents.names-sessions",
    "rex.server.automatic-restart-enabled",
    "rex.server.block-plugin-reload-enabled",
]
# Keys Rex stores as JSON inside a data value. They're kept as plain JSON in
# the repo so diffs are readable.
JSON_DATA = {"Workspace.customThemes"}

try:
    with open(current_path, "rb") as f:
        current = plistlib.load(f)
except (FileNotFoundError, plistlib.InvalidFileException):
    current = {}

if mode == "export":
    out = {}
    for k in KEYS:
        if k not in current:
            continue
        v = current[k]
        if k in JSON_DATA:
            v = json.loads(v)
        out[k] = v
    with open(json_path, "w") as f:
        json.dump(out, f, indent=2, sort_keys=True)
        f.write("\n")
    print(f"Exported {len(out)} Rex settings to {json_path}")
else:
    with open(json_path) as f:
        saved = json.load(f)
    for k, v in saved.items():
        if k not in KEYS:
            continue
        if k in JSON_DATA:
            v = json.dumps(v, separators=(",", ":")).encode()
        current[k] = v
    with open(new_path, "wb") as f:
        plistlib.dump(current, f, fmt=plistlib.FMT_BINARY)
    print(f"Imported {len(saved)} Rex settings from {json_path}")
EOF

if [ "$1" = import ]; then
  defaults import "$DOMAIN" "$tmp/new.plist"
fi
