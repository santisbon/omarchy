echo "Move the monitor layout saved by nwg-displays over to the monitor panel"

# Setup > Monitors opened nwg-displays, which saved its layout to
# ~/.config/hypr/monitors-gui.lua, loaded last by hypr/monitors.lua. The monitor
# panel in the top bar replaces it and saves each monitor's mode, position,
# scale and rotation by the physical monitor. A monitor connected now moves over
# to the panel; a rule the panel can't hold (a monitor that is off, mirrored,
# 10-bit, color-managed or with adaptive sync, or one not connected now) is
# copied into hypr/monitors.lua as written. monitors-gui.lua is kept as a backup.
gui_lua="$HOME/.config/hypr/monitors-gui.lua"
monitor_lua="$HOME/.config/hypr/monitors.lua"

# The launcher copied for users who existed before the panel ran nwg-displays
# through omarchy-launch-monitors, which is gone. A launcher of the user's own
# stays.
user_launcher="$HOME/.local/share/applications/nwg-displays.desktop"
if [[ -f $user_launcher ]] && grep -qx 'Exec=omarchy-launch-monitors' "$user_launcher"; then
  rm -f "$user_launcher"
  update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
fi

[[ -f $gui_lua ]] || exit 0

# Saving to the panel names the physical monitor behind each connector, which
# only a running Hyprland knows. Stay pending until the next update run in a
# desktop session.
if ! monitors_json=$(hyprctl monitors all -j 2>/dev/null) || [[ -z $monitors_json ]]; then
  echo "Waiting for a desktop session to move the nwg-displays layout to the monitor panel" >&2
  exit 75
fi

kept=$(mktemp)
trap 'rm -f "$kept"' EXIT

# Each block nwg-displays wrote is hl.monitor({ key = value, ... }), one key
# per line. Print the panel's arguments for a block it can hold, and copy the
# rest to $kept.
/usr/bin/python3 -I - "$gui_lua" "$kept" "$monitors_json" <<'PY' |
import json
import re
import sys

gui_lua, kept_path, monitors_json = sys.argv[1:]
connected = {m["name"] for m in json.loads(monitors_json)}
text = open(gui_lua, encoding="utf-8").read()
kept = []
for block in re.findall(r"hl\.monitor\(\{.*?\}\)", text, flags=re.S):
    props = {}
    for key, value in re.findall(r"^\s*(\w+)\s*=\s*(.+?),?\s*$", block[len("hl.monitor({"):-2], flags=re.M):
        props[key] = value.strip().strip('"')
    output = props.get("output", "")
    extras = set(props) - {"output", "mode", "position", "scale", "transform", "vrr"}
    if (
        output in connected
        and not extras
        and props.get("vrr", "0") == "0"
        and all(k in props for k in ("mode", "position", "scale"))
    ):
        print("\t".join([output, props["scale"], props["mode"], props["position"], props.get("transform", "0")]))
    else:
        kept.append(block)
with open(kept_path, "w", encoding="utf-8") as f:
    f.write("\n".join(kept) + ("\n" if kept else ""))
PY
  while IFS=$'\t' read -r output scale mode position transform; do
    omarchy-hyprland-monitor-persist "$output" "$scale" "$mode" "$position" "$transform" ||
      echo "Could not save $output's layout to the monitor panel; it stays in $gui_lua.bak"
  done

# The require that loaded monitors-gui.lua, and the comment above it, leave
# hypr/monitors.lua; rules the panel can't hold take their place.
if [[ -f $monitor_lua ]]; then
  target=$(readlink -f "$monitor_lua")
  tmp=$(mktemp "$target.XXXXXX")
  awk '
    /^-- Layout saved by nwg-displays/ { skipping = 1 }
    skipping && /^--/ { next }
    /require\("default\.hypr\.require_optional"\)\.module\("hypr\.monitors-gui"\)/ { skipping = 0; next }
    { skipping = 0; print }
  ' "$target" >"$tmp"
  if [[ -s $kept ]]; then
    {
      printf '\n-- From the layout nwg-displays saved, for what the monitor panel does not set.\n'
      cat "$kept"
    } >>"$tmp"
  fi
  chmod --reference="$target" "$tmp"
  mv "$tmp" "$target"
fi

mv "$gui_lua" "$gui_lua.bak"
