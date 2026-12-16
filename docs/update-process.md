# Update process

This document describes how an Oaxaca desktop is updated, as branch `oaxaca` of `santisbon/omarchy` implements it. There are two ways the [desktop packages](#the-desktop-packages) change:

1. `omarchy update`, the update the menu and the bar's update icon run: apt upgrade, migrations, hooks, tool updates and restart checks in one visible terminal.
2. A plain `sudo apt full-upgrade` (or Ubuntu's unattended-upgrades): nothing stops it, and the desktop's [migrations](#migration) then wait for a notification at the user's next login.

## Terms

### Omarchy names

Files on branch `oaxaca` keep Omarchy's names: commands are `omarchy-*`, the installed tree is `/usr/share/omarchy`, state lives under `~/.local/state/omarchy`. The distro's packaging runs `port/rename.sh` on a copy of the tree, so an installed system has `oaxaca-update`, `/usr/share/oaxaca` and `~/.local/state/oaxaca` instead (`PORT.md`). This document uses the names as they appear in this repository.

### The desktop packages

The Debian packages built from this branch by `santisbon/oaxaca`'s `packages/desktop`: `omarchy-config`, `omarchy-desktop`, `omarchy-shell`, `omarchy-themes` and `omarchy-tools`, installed as `oaxaca-config` and so on. `omarchy-tools` ships the commands in `bin/` and the migrations.

### Migration

A shell script in `migrations/`, named by a Unix timestamp, that repairs one user's files or the machine's state after a change the desktop packages made. `omarchy-migrate` runs each pending migration once per user, as that user ([`migrations.md`](../agents/skills/migrations.md)).

### Sudo keepalive

A background loop `omarchy-update` starts after the user authorizes sudo once. The loop runs `sudo -n true` every minute so that sudo's cached authorization, good for 10 minutes (`etc/sudoers.d/omarchy-sudo-timeout`, `Defaults timestamp_timeout=10`), never runs out during a long update.

### Update lock

A file lock, `${XDG_RUNTIME_DIR}/omarchy-update.lock`, held by `omarchy-update-lock` for as long as one update runs, so that a second update in the same user's session refuses to start.

### Sleep inhibitor

A `systemd-inhibit --what=sleep:idle --who=omarchy-update` process that `omarchy-update-stay-awake` starts for the length of the update, so that the machine neither suspends nor locks mid-upgrade.

## State and coordination files

| Path | Owner | Purpose |
| --- | --- | --- |
| `${XDG_RUNTIME_DIR}/omarchy-update.lock` | user | The [update lock](#update-lock). Without a runtime directory, `omarchy-update-lock` uses a validated mode-0700 `/tmp/omarchy-$UID/` instead. |
| `${XDG_RUNTIME_DIR}/omarchy-update-stay-awake/` | user | Private mode-0700 state of the [sleep inhibitor](#sleep-inhibitor), with the same `/tmp/omarchy-$UID/` fallback. |
| `/tmp/omarchy-update.log` | user | Transcript of `omarchy update`, written by `script(1)` and read by `omarchy-update-analyze-logs`. |
| `~/.local/state/omarchy/migrations/` | user | One empty file per [migration](#migration) this user has run. |
| `~/.local/state/omarchy/reboot-required` | user | A reboot request from a migration, checked by `omarchy-update-restart`. |
| `~/.local/state/omarchy/restart-*-required` | user | Requests to restart one component, checked and cleared by `omarchy-update-restart`. |
| `/run/reboot-required` | root | Ubuntu's reboot request, written by packages whose change takes effect at boot (the config package writes it too); cleared by the reboot, since `/run` is a tmpfs. |

## Migration layout

Migrations are `migrations/*.sh` in this repository and `/usr/share/omarchy/migrations/*.sh` on an installed system. They run as the current user through `omarchy-migrate`, which first waits up to 15 minutes for any running apt, apt-get, dpkg or unattended-upgrade process to finish; when one is still running after that, it runs nothing and leaves the migrations for the next login. Completion state is per user:

```text
~/.local/state/omarchy/migrations/<migration filename>
```

Every user gets a chance to run every migration; a new user starts with every shipped migration marked done (`omarchy-provision-user`). Migrations must be idempotent: when one user already repaired machine-wide state, the same migration does nothing for the next user. Privileged work in a migration uses `sudo`; run by `omarchy update`, migrations share its one sudo authorization, and `omarchy-migrate` asks for the password once before running them if that authorization was lost.

`omarchy-migrate --pending` prints the names of the pending migrations and exits 0 when there are any; with none pending it prints nothing and exits non-zero.

## Path 1: `omarchy update`

`bin/omarchy-update` runs these steps in order:

```text
omarchy-update
  ├─ re-run itself under script(1), logging to /tmp/omarchy-update.log
  ├─ omarchy-update-lock: take the update lock, or stop
  ├─ omarchy-update-requires-free-space: stop below 10 GiB free on /
  ├─ omarchy-update-confirm, unless -y
  ├─ authorize sudo once and start the sudo keepalive
  ├─ omarchy-snapshot create: a Timeshift snapshot on btrfs installs
  ├─ omarchy-update-stay-awake start
  ├─ omarchy-update-dev: fast-forward a dev-linked checkout
  ├─ omarchy-update-system-pkgs: apt-get update, then apt-get full-upgrade
  ├─ restart the shell when migrations are pending, so they reach current code
  ├─ omarchy-migrate
  ├─ omarchy-update-orphan-pkgs -y: apt-get autoremove --purge
  ├─ omarchy-update-analyze-logs: report failed initramfs or dpkg steps
  ├─ mark the first update done and clear the bar's update indicator
  ├─ omarchy-update-restart --services-only: marked services, then the shell
  ├─ omarchy-hook post-update
  ├─ omarchy-update-mise (a failure warns and the update continues)
  ├─ omarchy-update-flatpak (a failure warns and the update continues)
  ├─ omarchy-update-pkg-prune: apt-get autoclean
  ├─ omarchy-restart-browser
  ├─ stop the sudo keepalive
  ├─ omarchy-update-stay-awake stop
  └─ omarchy-update-restart --reboot-only: offer a reboot when one is needed
```

Behavior that the steps depend on:

- `omarchy update` is an ordinary script that runs with the caller's environment, so hooks and mise see the user's own `PATH`. `omarchy update` gains no privilege of its own beyond the `sudo` calls the script makes.
- Sudo: the update asks once, right after confirmation, inside `script`'s own pseudo-terminal (a password typed in the calling terminal does not carry in). The update runs `sudo true` rather than `sudo -v`, because under sudo's default `verifypw=all`, `-v` asks even when passwordless sudo is on. The [sudo keepalive](#sudo-keepalive) refreshes the cached authorization every minute until the steps that need sudo are done.
- Lost authorization: if the keepalive finds sudo's cached authorization gone (for example after an NTP clock step or a revoked temporary passwordless grant), it prints a warning, sends a critical sticky desktop notification ("Update needs your password") and records the loss. Before each step that needs sudo (the apt upgrade, migrations, orphan cleanup, service restarts, the Flatpak update and the cache prune), `omarchy-update` checks the authorization and asks for the password again when it is gone, then dismisses the notification. A failed re-authentication stops the update before that step, except before the Flatpak update, which is then skipped with the Flatpak warning.
- Snapshots: `omarchy-snapshot create` runs `timeshift --create --tags O` on an install whose root is btrfs, and keeps the newest five snapshots whose description starts with `omarchy-update`; snapshots taken in Timeshift's own window are never pruned. On ext4 or xfs, or without Timeshift, `omarchy-snapshot` exits 127 and the update continues silently; any other failure prints a warning and the update continues without a snapshot.
- The apt upgrade: `omarchy-update-system-pkgs` runs `sudo apt-get update` and then `sudo apt-get -y full-upgrade`, so a new kernel or a package whose dependencies changed is installed rather than held back. A failure stops the update before migrations. Under `-y`, dpkg answers its configuration-file question with `--force-confdef --force-confold`: it keeps a file the user edited and takes the package's version of one the user never edited.
- `-y` exports `OMARCHY_UPDATE_UNATTENDED=1`, which skips the confirmation and the reboot question; sudo authorization is still required. The orphan cleanup never asks during an update, with or without `-y`.
- The free-space check stops the update before confirmation when `/` has less than 10 GiB free. When free space cannot be read, the check passes. `OMARCHY_UPDATE_FORCE=1` skips it.
- Dev-link mode: when `OMARCHY_PATH` is a git checkout rather than `/usr/share/omarchy`, `omarchy-update-dev` fast-forwards that checkout from the remote branch it tracks (`git pull --ff-only`) before any package changes, so a checkout conflict stops the update first.
- The reboot prompt appears when `/boot` holds a newer kernel than the running one, when `/run/reboot-required` or the user's `reboot-required` marker exists, or when a running Hyprland's executable was replaced. Under `-y`, `omarchy-update-restart` prints the reboot command instead of asking.
- The sleep inhibitor starts after the snapshot and stops before the reboot prompt, because a confirmed reboot can end the update before its exit handler runs. When the update has no terminal, `omarchy-update-stay-awake` reuses a cached sudo authorization non-interactively rather than asking through polkit. Its cleanup accepts only caller-owned, mode-0600, single-link state and checks the recorded PID, process start time, owner and random token again before every signal.
- A failure leaves its output in the terminal and in `/tmp/omarchy-update.log`.

## What the desktop packages do while apt upgrades them

- The config package's `preinst` runs `omarchy-hyprland-reload-guard pause` in every running session before its files are unpacked, so no session reloads a half-written `/usr/share/omarchy/default/hypr`. Its `postinst` runs `omarchy-hyprland-reload-guard resume`, which reloads each session once; it resumes on dpkg's abort paths too.
- The config package's `postinst` writes `/run/reboot-required` when it adds a kernel module option that takes effect only at boot: the Wi-Fi 7 setting from `install/hardware/intel/fix-wifi7-eht.sh`.
- Migrations never run inside dpkg: they need the user's home directory, session and sometimes a password, so they run afterwards, from `omarchy update` or at the next login.

## Path 2: a plain `sudo apt full-upgrade`

Nothing guards apt: a direct upgrade installs new desktop packages like any other, and the update's other steps (snapshot, hooks, mise, Flatpak, restart checks) do not run with it. The desktop's migrations then wait for the user:

```text
sudo apt full-upgrade
  └─ at that user's next login
       ├─ graphical-session.target starts
       ├─ omarchy-migrate-notify.service starts after it
       ├─ omarchy-migrate-notify runs omarchy-migrate --pending
       ├─ if this user has pending migrations, show a notification
       └─ a click opens a terminal running omarchy-migrate
```

Login is the only trigger. dpkg writes `/usr/share/omarchy/migrations` during every upgrade, `omarchy update`'s included, so a watcher on that folder would announce migrations that the visible update terminal is about to apply. For the same reason the notifier does nothing while this user's [update lock](#update-lock) is held, and checks the lock again after waiting for the notification server.

- The notifier reads only its own user's runtime directory. An update started without `XDG_RUNTIME_DIR` takes its lock under `/tmp/omarchy-$UID/`, which the notifier does not check, so such an update can leave a redundant notification.
- `omarchy-update-stay-awake` starts the sleep inhibitor with the lock's file descriptor closed. Otherwise an update killed before its cleanup would leave the inhibitor holding the lock, which would block later updates and silence the notifier at every login.
- The notifier waits for a notification server before sending, because `graphical-session.target` can be reached before the shell claims `org.freedesktop.Notifications`.
- The notifier only prompts; it never runs migrations by itself.
- A session already open when another user upgrades is not checked again until its next login, or until that user runs `omarchy-migrate` or `omarchy update`.
- A new user's first login runs first-run setup, which marks every shipped migration done and then starts the notifier itself.

Ubuntu's unattended-upgrades also changes packages without `omarchy update`. On Oaxaca, unattended-upgrades installs only the origins that `oaxaca-base` lists in `/etc/apt/apt.conf.d/51oaxaca-unattended-upgrades` (`Ubuntu:stonking`, `Ubuntu:stonking-security`, `UbuntuESMApps:stonking-apps-security`, `UbuntuESM:stonking-infra-security`), so the desktop packages, which come from the distro's own apt repository, move only through `omarchy update` or a manual apt upgrade.

`pacman`, `yay`, `paru` and `makepkg` exist on an installed system only as stand-ins at the end of `PATH` (`/usr/lib/omarchy/arch-standins`, each a link to `omarchy-arch-standin`) that explain the distro uses apt, for plugins and themes written for Omarchy that call them.

## Shell update indicator

The bar widget `omarchy.system-update` (`shell/plugins/bar/widgets/SystemUpdate.qml`) runs `omarchy-update-available` when the shell starts and every six hours. Clicking its icon opens `omarchy-update` in a floating terminal.

`omarchy-update-available` runs without privileges and never refreshes apt's package lists itself: apt's own `apt-daily.timer` refreshes them once a day, because the config package sets `APT::Periodic::Update-Package-Lists "1"` (installed as `/etc/apt/apt.conf.d/20oaxaca-periodic` by `santisbon/oaxaca`'s `packages/desktop/debian/install-tree.sh.in`). It reports:

- new commits on the remote branch a dev-linked checkout tracks, after a quiet `git fetch` (a failed fetch falls back to the existing remote-tracking state);
- upgradable desktop packages, from `apt list --upgradable`, whose lines have the form `name/suite new-version arch [upgradable from: old-version]` (the format `bin/omarchy-update-available`'s comment documents), printed as `name old -> new`;
- any upgradable package at all, until this user's first `omarchy update` has finished (the `first-update` done marker), so that a machine installed from older media is offered its first update.

It exits 0 with the list on standard output when there is something to update, and non-zero with "Omarchy is up to date" otherwise. `omarchy update` clears the indicator itself once the upgrade went through, rather than checking again.

## Versions

There are no update channels: every install follows the distro's one published apt repository. `omarchy-version` prints the installed version of `omarchy-tools` (`dpkg-query -W -f='${Version}'`), for example `4.6.1+git20261216.539.2789fa89-0oaxaca1`, a test build made on 2026-12-16: Omarchy's tag, the date, count and hash of this branch's commit, and the Debian revision. For a dev-linked checkout it prints `dev (<short hash>)`.

## Update-related commands

| Command | What it does |
| --- | --- |
| `omarchy-update` | The update. Adds transcript logging, confirmation, the snapshot and restart checks around the locked, sleep-inhibited pipeline. |
| `omarchy-update-lock` | Hidden. Holds the update lock while its child runs. |
| `omarchy-update-stay-awake` | Hidden. Starts or stops the sleep inhibitor, restoring only the idle state it changed. |
| `omarchy-update-requires-free-space` | Hidden. Stops the update below 10 GiB free on `/`. |
| `omarchy-update-confirm` | The confirmation screen of `omarchy update`. |
| `omarchy-update-dev` | Fast-forwards a dev-linked checkout; does nothing for a package install. |
| `omarchy-snapshot` | `create` takes a Timeshift snapshot and prunes the update's own to five; `restore` opens Timeshift's window. Exits 127 where there are no snapshots. |
| `omarchy-update-system-pkgs` | `apt-get update` and `apt-get full-upgrade`. |
| `omarchy-migrate` | Runs this user's pending migrations; `--pending` lists them. |
| `omarchy-migrate-notify` | Hidden. The login notification for pending migrations, started by `omarchy-migrate-notify.service`. |
| `omarchy-update-user-notify` | Hidden. An older name of `omarchy-migrate-notify`, which it runs. |
| `omarchy-update-orphan-pkgs` | Lists the packages `apt-get autoremove` would remove and removes them after a prompt, or without one under `-y`; without a terminal and without `-y` it only reports. |
| `omarchy-update-analyze-logs` | Scans this update's part of `/tmp/omarchy-update.log` for a failed `update-initramfs` and for dpkg's "Sub-process /usr/bin/dpkg returned an error code". |
| `omarchy-update-available` | The bar widget's update check. |
| `omarchy-update-status` | Hidden. Clears the bar's update indicator, for an update started by an older `omarchy-update` that still calls it. |
| `omarchy-update-restart` | Restarts the components named by `restart-*-required` markers and always the shell (`--services-only`), and offers the reboot (`--reboot-only`). |
| `omarchy-update-mise` | `MISE_MINIMUM_RELEASE_AGE=0 mise up`, which skips mise's waiting period for new releases. |
| `omarchy-update-flatpak` | `sudo flatpak update --system` for the apps the menu installs, then `flatpak update --user`. |
| `omarchy-update-pkg-prune` | `apt-get autoclean`, which deletes cached `.deb` files that no configured source still offers. |
| `omarchy-update-firmware` | Firmware updates with fwupd; not part of `omarchy update`. |
| `omarchy-update-time` | Restarts `systemd-timesyncd`; not part of `omarchy update`. |
