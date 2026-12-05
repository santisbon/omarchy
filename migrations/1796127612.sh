echo "Move the agent account dispatchers to ~/.local/state/omarchy"

# ~/.local/share/omarchy is a link to /usr/share/omarchy on an install upgraded
# from Omarchy 3, where the dispatchers can't be written. Any an earlier release
# wrote in the old directory stay: a session from before this has only those.
pam_env=/etc/security/pam_env.conf
if grep -qF '@{HOME}/.local/share/omarchy/agent-accounts/bin' "$pam_env"; then
  sudo sed -i 's|@{HOME}/\.local/share/omarchy/agent-accounts/bin|@{HOME}/.local/state/omarchy/agent-accounts/bin|' "$pam_env"
fi

# The PATH line written by install/config/ssh-command-path.sh before the
# dispatchers existed puts mise's shims right after ${PATH}; the dispatchers go
# in front of them, as on a new install.
if grep -qE '^PATH[[:space:]]+DEFAULT=\$\{PATH\}:@\{HOME\}/\.local/share/mise/shims' "$pam_env" &&
  ! grep -qF '@{HOME}/.local/state/omarchy/agent-accounts/bin' "$pam_env"; then
  sudo sed -i -E 's|^(PATH[[:space:]]+DEFAULT=\$\{PATH\}:)(@\{HOME\}/\.local/share/mise/shims)|\1@{HOME}/.local/state/omarchy/agent-accounts/bin:\2|' "$pam_env"
fi

omarchy-agent-account-dispatch
