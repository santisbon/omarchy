echo "Replace Nautilus with Files as the file manager"

# Files comes from the distro's apt repository as a dependency of the
# omarchy-desktop package. Until an update has brought it, keep Nautilus and
# stay pending, so folders always have a file manager.
if omarchy-pkg-missing folio; then
  echo "Waiting for the omarchy-desktop package that brings Files" >&2
  exit 75
fi

# The folio package conflicts with nautilus (both ship
# org.freedesktop.FileManager1.service), so apt removed Nautilus and its
# previewer, gnome-sushi, when it installed Files. Nautilus's Python extension
# support needs only libnautilus-extension4 and stays behind: remove it too,
# unless something else installed needs it.
if omarchy-pkg-present python3-nautilus; then
  mapfile -t removing < <(LC_ALL=C apt-get -s remove -- python3-nautilus | awk '$1 == "Remv" { print $2 }')
  if [[ ${removing[*]} == python3-nautilus ]]; then
    sudo apt-get remove -y -- python3-nautilus
  fi
fi

# The packaged mimeapps.list names Files, but a personal one in ~/.config
# still wins, so point any Nautilus association there at Files too.
user_mimeapps="$HOME/.config/mimeapps.list"
if [[ -f $user_mimeapps ]] && grep -q "org.gnome.Nautilus.desktop" "$user_mimeapps"; then
  sed --follow-symlinks -i 's/org\.gnome\.Nautilus\.desktop/folio.desktop/g' "$user_mimeapps"
fi

# A dock that still pins Nautilus pins Files instead.
shell_json="$HOME/.config/omarchy/shell.json"
if [[ -f $shell_json ]] && grep -q '"org.gnome.Nautilus"' "$shell_json"; then
  sed --follow-symlinks -i 's/"org\.gnome\.Nautilus"/"folio"/' "$shell_json"
fi
