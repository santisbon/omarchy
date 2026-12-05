# First-boot owner setup (omarchy-provision-owner) is drawn in kmscon: real
# fonts in place of the console's one bitmap font, and a keyboard read through
# XKB, so the password typed in the form is typed in the layout the form set.
# kmscon is Ubuntu's (package kmscon, a dependency of the desktop); this file
# uses only options its 10.0.x releases have.
#
# kmscon takes its keyboard layout once, at its start. The keyboard step sets a
# layout, so setup has kmscon started again once the layout differs from the one
# kmscon was started with: OMARCHY_KMSCON_XKB, which the command it runs finds
# in its environment beside OMARCHY_KMSCON=1.
#
#   omarchy_keymap_xkb <layout[:variant]>   XKB "layout model variant options"
#                                           for the form's layout, with US
#                                           first for one with no Latin letters
#   omarchy_kmscon <log> <layout[:variant]> <command...>
#       run command in kmscon on this VT; returns when kmscon ends

OMARCHY_KEYBOARD_FILE=${OMARCHY_KEYBOARD_FILE:-/etc/default/keyboard}

# The model and options come from Debian's keyboard file, the layout and variant
# from the form. A layout that types no Latin letters goes after US, a
# Shift+Shift away, as the desktop does it (default/hypr/input.lua), so a
# password typed as kmscon starts types alike at the login screen.
omarchy_keymap_xkb() {
  local layout=${1%%:*} variant="" model="" options="" i moved=0 us_variant="" others="" other_variants=""
  local -a layouts variants
  [[ $1 == *:* ]] && variant=${1#*:}
  layout=${layout:-us}
  if [[ -r $OMARCHY_KEYBOARD_FILE ]]; then
    model=$(. "$OMARCHY_KEYBOARD_FILE" 2>/dev/null; printf '%s' "${XKBMODEL:-}")
    options=$(. "$OMARCHY_KEYBOARD_FILE" 2>/dev/null; printf '%s' "${XKBOPTIONS:-}")
  fi

  # Serbian Latin (rs with a latin variant) types Latin letters, so it stays native.
  local first_variant=${variant%%,*}
  [[ ${layout%%,*} == "rs" && $first_variant == latin* && $first_variant != latinunicode* ]] ||
  case ${layout%%,*} in
    af | am | ara | bd | bg | by | et | ge | gr | il | in | iq | ir | kg | kh | kz | la | lk | mk | mm | mn | mv | np | rs | ru | sy | th | tj | ua)
      IFS=, read -ra layouts <<<"$layout"
      IFS=, read -ra variants <<<"$variant"
      for i in "${!layouts[@]}"; do
        if ((!moved)) && [[ ${layouts[i]} == us ]]; then
          us_variant=${variants[i]:-} moved=1
        else
          others+=,${layouts[i]} other_variants+=,${variants[i]:-}
        fi
      done
      layout=us$others variant=$us_variant$other_variants
      [[ $variant == *[!,]* ]] || variant=""
      [[ $options == *grp:* ]] || options=${options:+$options,}grp:shifts_toggle
      ;;
  esac

  printf '%s %s %s %s\n' "$layout" "${model:--}" "${variant:--}" "${options:--}"
}

# Pixel height for about 180 columns (cells are 0.6 of the height wide), as
# many as the console's own font gives a laptop panel: the 81-column logo then
# spans under half the screen. At least 44 rows (a row is 1.33 of the height),
# so an ultrawide panel is sized by its height, and never under 14 px, which a
# small screen stays readable at.
omarchy_kmscon_font_size() {
  local w h size
  { IFS=, read -r w h </sys/class/graphics/fb0/virtual_size; } 2>/dev/null || { w=1280 h=800; }
  size=$((w / 108))
  ((h / 58 < size)) && size=$((h / 58))
  ((size < 14)) && size=14
  printf '%s' "$size"
}

omarchy_kmscon() {
  local log=$1 keyboard=$2 layout model variant options
  shift 2

  (
    export OMARCHY_KMSCON=1 OMARCHY_KMSCON_XKB
    OMARCHY_KMSCON_XKB=$(omarchy_keymap_xkb "$keyboard")
    read -r layout model variant options <<<"$OMARCHY_KMSCON_XKB"
    [[ $model == "-" ]] && model=""
    [[ $variant == "-" ]] && variant=""
    [[ $options == "-" ]] && options=""

    # C.UTF-8: bash string lengths count characters, and gum's width tables
    # stay on narrow ambiguous-width glyphs, as kmscon draws them. The
    # console's size would stand in for kmscon's grid: tput reads COLUMNS and
    # LINES first. The palette is Tokyo Night, as the console's below kmscon.
    # --no-issue: kmscon would print /etc/issue ahead of the command.
    export LANG=C.UTF-8
    unset LC_ALL COLUMNS LINES

    exec kmscon \
      --vt="$(tty)" \
      --oneshot \
      --no-reset-env \
      --no-issue \
      --no-mouse \
      --dpms-timeout=0 \
      --font-engine=pango \
      --font-name="JetBrainsMono Nerd Font,monospace" \
      --font-size="$(omarchy_kmscon_font_size)" \
      --xkb-layout="$layout" \
      ${model:+--xkb-model="$model"} \
      ${variant:+--xkb-variant="$variant"} \
      ${options:+--xkb-options="$options"} \
      --palette=custom \
      --palette-black="26, 27, 38" \
      --palette-red="247, 118, 142" \
      --palette-green="158, 206, 106" \
      --palette-yellow="224, 175, 104" \
      --palette-blue="122, 162, 247" \
      --palette-magenta="187, 154, 247" \
      --palette-cyan="125, 207, 255" \
      --palette-light-grey="169, 177, 214" \
      --palette-dark-grey="65, 72, 104" \
      --palette-light-red="247, 118, 142" \
      --palette-light-green="158, 206, 106" \
      --palette-light-yellow="224, 175, 104" \
      --palette-light-blue="122, 162, 247" \
      --palette-light-magenta="187, 154, 247" \
      --palette-light-cyan="125, 207, 255" \
      --palette-white="192, 202, 245" \
      --palette-foreground="169, 177, 214" \
      --palette-background="26, 27, 38" \
      --login -- "$@" >>"$log" 2>&1
  ) || true
}
