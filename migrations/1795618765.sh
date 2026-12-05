echo "Point git's GitHub credentials at gh's current path"

# gh auth setup-git writes gh's own path into git's config. A path into one of
# mise's versioned installs is gone once mise updates gh, and git can no longer
# push over HTTPS. A logged-in gh writes its current path instead; without a
# login there is nothing to point at, so the stale lines go.
stale='/mise/installs/gh/'
if git config --global --get-regexp '^credential\..*\.helper$' 2>/dev/null | grep -q "$stale"; then
  if omarchy-cmd-present gh && gh auth status >/dev/null 2>&1; then
    gh auth setup-git
  else
    for host in https://github.com https://gist.github.com; do
      git config --global --unset-all "credential.$host.helper" "$stale" || (( $? == 5 ))
    done
  fi
fi
