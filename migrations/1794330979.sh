echo "Replace Nautilus with Files as the file manager"

# Files comes from the distro's apt repository as a dependency of the
# omarchy-desktop package. Until an update has brought it, keep Nautilus and
# stay pending, so folders always have a file manager.
if omarchy-pkg-missing folio; then
  echo "Waiting for the omarchy-desktop package that brings Files" >&2
  exit 75
fi

# Nautilus goes, with its Python extension support and its previewer. Only
# these: Papers and nautilus-dropbox (which ships the dropbox command) need
# only libnautilus-extension4, which stays. apt-get's simulation names every
# package the removal would take; an extension installed on top goes with
# them, and anything else that needs Nautilus keeps it, and Files stays the
# second file manager: both would own org.freedesktop.FileManager1.service.
nautilus_packages=()
for package_name in nautilus python3-nautilus gnome-sushi; do
  omarchy-pkg-present "$package_name" && nautilus_packages+=("$package_name")
done

removing=()
needed_by=""
if (( ${#nautilus_packages[@]} )); then
  mapfile -t removing < <(LC_ALL=C apt-get -s remove -- "${nautilus_packages[@]}" | awk '$1 == "Remv" { print $2 }')
  needed_by=$(printf '%s\n' "${removing[@]}" | grep -v -e nautilus -e '^gnome-sushi$' || true)
fi

if [[ -n $needed_by ]]; then
  echo "Keeping Nautilus as the file manager: ${needed_by//$'\n'/, } still need it."
  echo "To switch to Files, remove those, then run: rm ~/.local/state/omarchy/migrations/1794330979.sh && omarchy-migrate"

  # The packaged mimeapps.list names Files, which is not the file manager here, so
  # folders would open in whatever else claims them. Nautilus opens them,
  # unless a personal list already says what does: the desktop's own, the
  # one in ~/.config, or the older one in ~/.local/share.
  personal_lists=(
    "${XDG_CONFIG_HOME:-$HOME/.config}/hyprland-mimeapps.list"
    "${XDG_CONFIG_HOME:-$HOME/.config}/mimeapps.list"
    "${XDG_DATA_HOME:-$HOME/.local/share}/applications/mimeapps.list"
  )
  if ! grep -qs '^inode/directory=' "${personal_lists[@]}"; then
    xdg-mime default org.gnome.Nautilus.desktop inode/directory
  fi
else
  if (( ${#removing[@]} )); then
    # Remove exactly what was checked above, so a package installed since then
    # stops the removal instead of going with it.
    sudo apt-get remove -y -- "${removing[@]}"
  fi

  # The packaged mimeapps.list now names Files, but a personal one in ~/.config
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
fi
