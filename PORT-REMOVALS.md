# What branch `oaxaca` removed from Omarchy

This document lists every feature of Omarchy that branch `oaxaca` of `santisbon/omarchy` does not have, why it was removed, whether that reason holds on Ubuntu, and what restoring it would take. The audit behind it was written on 2026-10-16, after three removals turned out to be wrong: the agent skills (deleted as Omarchy's contributing workflow, though seven of their nine files are help for users), the update snapshots (deleted with Limine, though only the boot menu needed Limine), and the launcher's handling of desktop ids that end in `.desktop`. Features restored since then are not in the sections about removals: they are listed once, in [Restored](#restored), at the end, with the choice that records each.

Branch `oaxaca` follows the rule the distro's Ubuntu base follows: nothing is installed and then removed. Branch `oaxaca` starts from a minimal base, Ubuntu's own configuration plus the parts of Omarchy the desktop needs to run, and adds each further Omarchy feature by a recorded choice that gives a reason that holds on Ubuntu. "Omarchy does it on Arch" is not such a reason by itself: some of Omarchy's fixes exist because of how Arch builds the system (mkinitcpio leaves modules out of the initramfs unless told; Ubuntu's initramfs-tools does not). Restoring an item below is such an addition: it is written for Ubuntu, recorded as a choice in the build repository's `docs/6 - omarchy-port.md`, and is not a revert of the commit that removed Omarchy's version.

## Terms

Each entry uses only terms defined above it.

### Omarchy and branch `oaxaca`

Omarchy is the Arch Linux desktop the Oaxaca distro follows, at its release tag `v4.6.1`. Branch `oaxaca` of `santisbon/omarchy` rewrites Omarchy for Ubuntu (`PORT.md`). The sections before [Left out of the merge of Omarchy v4.0.6](#left-out-of-the-merge-of-omarchy-v406) are the audit of branch `oaxaca` against `v4.0.4` and what was restored since; each section named for a merge covers what that Omarchy tag added and branch `oaxaca` leaves out. The distro's build repository, `santisbon/oaxaca`, packages it (`packages/desktop`) and holds the distro's design documents under `docs/`.

### stonking

Ubuntu 26.10, the base series. "In stonking" means Launchpad lists the package as published for that series, checked 2026-10-16.

### Choice

A numbered decision in one of the build repository's step documents. "docs/6" is `docs/6 - omarchy-port.md` there, "docs/1" is `docs/1 - policy.md`, "docs/0" is `docs/0 - plan.md`, "docs/4" is `docs/4 - session.md` and "docs/7" is `docs/7 - image-installer.md`; "docs/6, choice 15" is the 15th choice in docs/6.

### Verdicts

- **Justified**: the reason for removing the feature holds.
- **Replaced**: the distro does the same job another way, named in the row.
- **Partial**: the reason does not hold for all of the feature: part of it can come back within Oaxaca's requirements (Secure Boot with any MOK enrollment presented step by step, Ubuntu's signed GRUB and kernel, packages from Ubuntu's archive, vendor apt repositories, the Snap Store, Flathub or the distro's own apt repository), or it can come back another way.

Features whose reason did not hold at all were restored and are listed in [Restored](#restored).

## How the audit was done

The deleted files are `git diff --name-status --diff-filter=D v4.0.4 oaxaca` on this branch: 321 files. The 106 migrations among them are covered in `migrations/README.md`; the deleted tests are listed in [Tests](#tests) below. The rest, 183 files, plus the 70 menu entries removed from `default/omarchy/omarchy-menu.jsonc`, the 97 package names that Omarchy's `install/omarchy-base.packages` has and branch `oaxaca`'s does not, and the features cut inside the 121 files both sides have, were read one by one against the reasons recorded in `santisbon/oaxaca`'s docs and in `santisbon/omarchy`, and checked against stonking on Launchpad, the Snap Store (`snap info`), Flathub, vendor apt repositories, mainline Linux 7.3 and the live root filesystem built 2026-10-16.

## What the audit found overall

- **No commit says why anything was removed.** The commits that deleted the files, `ef4c9211` "Port Omarchy v4.0.4 to Ubuntu", `c304e943` "Trim pre-installed software", `4b680c26` "Remove features we provide through Ubuntu", `3c21fd64` "Don't customize firewall" and `963b196e`, have no message body. Every recorded reason is in docs/6, docs/1, docs/0, `PORT.md` or the comments in branch `oaxaca`'s package list.
- **The preinstall trim rested on one choice.** docs/6 choice 15 ("nothing of Omarchy's taste") dropped Omarchy's command-line tools and preinstalled apps; neither the plan nor the policy has a rule about what to preinstall. Some of what went was basic (no `unzip`, no calculator, no system monitor), and some was still wired into branch `oaxaca`'s own files (the prompt, the `ls` and `cd` aliases, the debug report).
- **Removals were coupled to Limine and Snapper wholesale.** Snapshots, the factory reset and two ASUS display fixes went because Omarchy delivered them through Limine or Snapper, though the feature itself works with GRUB and Timeshift.
- **Reasons that expired were not revisited.** Brave and Edge went as "proprietary builds replaced by open counterparts" and stayed gone after Chrome and VS Code came back; the `ic`/`ix`/`icx` aliases stayed gone after tmux came back.
- **Some "Ubuntu's configuration" removals dropped a reason specific to this desktop.** Wi-Fi power save, the SSH keepalive and the out-of-memory killer's scope had such reasons.
- **The rule "Delete rather than stub" was not followed through.** Scripts were kept with nothing calling them, and kept scripts called deleted programs ([Broken references](#broken-references-and-leftovers)).

## Commands, launchers and menu entries

85 deleted files under `bin/` and `applications/` and 70 removed menu entries, grouped by feature. The commits that deleted them, `ef4c9211` (47 files), `c304e943` (37) and `963b196e` (the HEY handler), give no reason per item; the reasons are from docs/6, docs/1, docs/0 and `PORT.md`.

### Replaced

| Feature | What does the job instead |
|---|---|
| The AUR commands | Install > Package, Snap and Flatpak; `omarchy-pkg-aur-add`, `-install` and `-accessible` are back as stand-ins that tell plugins written for Omarchy that the distro uses apt (docs/6 choice 86, [Restored](#restored)) |
| pacman upkeep | `omarchy-update-system-pkgs` with apt |
| The 32-bit GPU libraries | `omarchy-install-32bit-graphics` |
| The local package test | `UPSTREAM_DIR=… scripts/build.sh` in the build repository |
| Learn > Arch | Learn > Ubuntu |
| The preinstalled web-app launchers | Install > Web App (Omarchy's set could come back as presets) |
| HEY: its launcher, its mailto handler (`omarchy-webapp-handler-hey`, which Omarchy makes the default for mailto links) and the Super+Shift+E email bindings (`applications.lua`, `mimeapps.list`) | Super+Shift+E opens Thunderbird (docs/6 choice 27, the maintainer's request); HEY itself can be added with Install > Web App |
| LM Studio | Install > Flatpak |

### Justified

| Feature | Why it stays out |
|---|---|
| Battle.net: its installer, remover and launcher, with its desktop entry and window rules under `default/` | umu-launcher is not in stonking |
| Install > Gaming > Epic Games, with its installer `omarchy-install-gaming-epic`, its English menu label and its tests; Remove > Gaming > Epic Games and `omarchy-remove-gaming-epic` stay, shown only while `epic-games-launcher` is installed, for machines that installed the launcher from the menu before | the distro's maintainer's decision (2026-12-10, docs/6 choice 149): games the launcher runs under its built-in GE-Proton11-14 don't see game controllers, because GE-Proton's own `libxkbcommon.so.0.9.2` comes first on the library path and Ubuntu's SDL3 needs libxkbcommon 1.10 or newer, so Wine's controller driver cannot load SDL; and Fortnite crashed four times in testing, each within three minutes of starting and at the same instruction in code loaded from memory (most likely Easy Anti-Cheat's Linux module), on the NVIDIA and the Intel GPU alike |
| ONCE | a GitHub binary, and it needs Docker |
| ChatGPT desktop, Grok Bot, Hermes Desktop, Perplexity | only third parties' snaps or nothing; web apps and the agents cover them |
| T3 Code | a GitHub release only |
| Hibernation: `omarchy-hibernation-setup` (a swap file at `/swap/swapfile` sized for RAM, resume wiring through mkinitcpio and a Limine drop-in), `omarchy-hibernation-remove`, `omarchy-hibernation-available`, and the menu's Hibernate entry | out of the first release in every configuration, for scope (the distro's docs/1, section 5): hibernation needs swap sized to RAM on the encrypted disk, resume wiring in Ubuntu's initramfs, and a port of Omarchy's scripts away from Limine, btrfs and mkinitcpio. With Secure Boot on, the kernel's lockdown also blocks hibernation (`/sys/power/disk` reads `[disabled]`). May come later: as an opt-in with Secure Boot off (docs/1, section 5), and with Secure Boot on as well if RFC patches posted to linux-pm on 2026-10-08, which let a locked-down kernel hibernate by signing the saved memory with a TPM key, are merged and reach Ubuntu's kernel (docs/1, "Suspend, hibernate and Secure Boot") |
| Direct boot of a UKI, Limine's refresh | the distro boots with GRUB only |
| Package channels | the distro's apt repository has none |
| Upgrade to Quattro | Omarchy's migration from Omarchy 3 to Omarchy 4 (Quattro); no Oaxaca install ever ran Omarchy 3 |
| Log upload (`omarchy-upload-log`, and `omarchy-debug`'s 24-hour shareable URL on logs.omarchy.org), the Omarchy Discord | Omarchy's own services |
| The preinstalls toggle | nothing removable is preinstalled |
| Docker Engine: the packages (`docker.io`, `docker-buildx`, `docker-compose-v2`), the daemon setup (`install/config/docker.sh`), sudoless Docker, the Docker databases, the Docker TUI (lazydocker, not in stonking either) | Docker is not preinstalled: the distro's maintainer's decision (2026-10-16, docs/6 choice 71); Docker Desktop is installable instead, and runs its own engine in a virtual machine (Restored, below, choice 85) |
| Windows VM | it runs in a Docker container, so it stays out with Omarchy's Docker (choice 71). Docker Desktop (choice 85) does not bring it back: the container image, `dockurr/windows`, needs the host's `/dev/kvm`, and its README says "Docker Desktop on Linux, macOS, and Windows 10 does not currently provide KVM access to containers and is therefore not supported" (read 2026-10-17); Omarchy's `omarchy-windows-vm` also drives the root-owned Docker Engine daemon, not Docker Desktop's per-user one |
| Brave, Edge and Zen (Install > Browser, with their remove and default-browser entries) | the distro's maintainer's decision (2026-10-16, docs/6 choice 74); the menu keeps Chromium, Chrome, Brave Origin and Firefox, and the browser-detection lists still recognize these if installed another way |
| Helix, Cursor and Zed (Install > Editor) | the distro's maintainer's decision (2026-10-16, docs/6 choice 74); the menu keeps VS Code, VSCodium, Sublime Text, Vim and Emacs, and Helix's theme template still themes a Helix installed another way |
| Sunshine, the game-streaming host, with its installer and remover | the distro's maintainer's decision (2026-10-16, docs/6 choice 78); Flathub's `dev.lizardbyte.app.Sunshine` stays installable through Install > Flatpak |
| Omarchy's own apps try, omawrite (with its Super+Shift+W binding), omacut and omacalc | the distro's maintainer's decision (2026-10-16, docs/6 choice 80): none has a release build to install without a package of the distro's own (try needs Ruby, which choice 71 keeps out), and GNOME Calculator replaced omacalc (choice 47) |
| The six Nerd Font installers (Install > Style > Font) and `omarchy-install-font` | the distro's maintainer's decision (2026-10-16, docs/6 choice 72): nothing in Omarchy uses these fonts by name; Style > Font already offers the image's monospace fonts, and its one Nerd Font, JetBrains Mono, carries the icon glyphs |
| OpenClaw: installer, remover, CLI installer, launcher, onboarding, and its branches in `omarchy-default-agent` and `omarchy-agent` (`omarchy default agent openclaw`) | the distro's maintainer's decision (2026-10-16, docs/6 choice 73); Omarchy installs it from its own npm-based package |
| The PHP development environment (Install and Remove > Development > PHP, with PHP, Laravel and Symfony, and the Symfony branches of `omarchy-install-dev-env` and `-remove-dev-env`) | nothing in the desktop uses PHP; Symfony was removed when branch `oaxaca` was first ported to Ubuntu, PHP and Laravel by the distro's maintainer's decision (2026-10-16, docs/6 choice 41) |

## System, install and hardware files

The 92 files deleted under `install/`, `etc/` and `default/` went in four port commits, none of whose messages gives a reason: `ef4c9211` "Port Omarchy v4.0.4 to Ubuntu" (60 files), `4b680c26` "Remove features we provide through Ubuntu" (29), `c304e943` "Trim pre-installed software" (2), `3c21fd64` "Don't customize firewall" (1). The reasons below are from docs/6, docs/1, docs/4 and `PORT.md`. Facts were read from the live root filesystem tarball built 2026-10-16 (kernel 7.3.0-9), stonking's packages on Launchpad, and mainline Linux 7.3-rc7.

### Replaced

| Feature | What does the job instead |
|---|---|
| mkinitcpio files | initramfs-tools, `oaxaca-nvidia`'s hook, `oaxaca-base`'s Thunderbolt option |
| Snapper, and the snapshots `omarchy-snapshot` and `omarchy-update` took through Snapper and Limine | Timeshift on btrfs (docs/6 choice 38) |
| SDDM's Wayland greeter | `oaxaca-session` |
| The passwordless keyring (`install/user/default-keyring.sh`, and its steps in `install/user/all.sh` and `install/login/all.sh`) | the keyring unlocked by the login password (docs/4 choice 14) |
| Plymouth's theme file | the distro's plymouth package |
| `nsswitch.conf` | Ubuntu's, with mDNS |
| The DNS and timezone sudoers rules | `omarchy-dns` on nmcli and D-Bus; `omarchy-timezone` |
| The icon links, Chromium's first-run preferences | the distro's own setup |
| The Bluetooth pairing agent (`bt-agent.service`, enabled in `install/user/first-run/enable-user-units.sh`) | blueman's applet, which autostarts |
| CUPS hardening | Ubuntu's `cups-browsed` runs as its own user, browses only DNS-SD and has an AppArmor profile; `CreateRemoteCUPSPrinterQueues No` is the one setting missing |
| NVIDIA drivers (`nvidia.sh`) | `oaxaca-drivers-install` with Canonical's signed modules, including the 580 branch for GPUs before Turing |
| Vulkan drivers (`vulkan.sh`) | `mesa-vulkan-drivers`, in the image |
| Motorcomm YT6801 Ethernet (`fix-yt6801-ethernet-adapter.sh`) | the in-kernel `dwmac-motorcomm` |
| The Surface's Marvell Wi-Fi firmware (`surface.sh`) | `linux-firmware-marvell-wireless`, in the image |
| Most of the Surface and MacBook SPI keyboard modules | Ubuntu's initramfs already holds them; the one each lacks came back (see [Restored](#restored)) |

### Justified

| Feature | Why it stays out |
|---|---|
| pacman's update guard, configuration and mirrors | Ubuntu uses apt |
| Limine | the distro boots with GRUB (docs/1 section 6) |
| The hibernate branch of the ASUS sleep hook | hibernation is out |
| Shutdown timeouts and open-file limits | taste; Ubuntu's user manager already stops in 5 s |
| plocate tuning, dirmngr keyservers, sudo's password tries | Ubuntu's defaults |
| zram and zswap, and the zram tuning in `99-omarchy-sysctl.conf` | swap on zram is not used |
| resolved's multicast setting | a no-op on Ubuntu |
| faillock: `etc/security/faillock.conf` (10 tries, 120 s) and its use in `omarchy-apply-lock` and `install/config/all.sh` | Ubuntu's PAM stack has no `pam_faillock` |
| The powerprofilesctl shebang | Ubuntu's is already `/usr/bin/python3` |
| Omarchy's ISO provisioning (the deferred install that asked for the owner at first boot) | Calamares installs and asks for the user itself; the factory reset, which shares its first-boot form, is back (see [Restored](#restored), choice 87) |
| Network cleanup | archinstall leftovers |
| TUXEDO and Slimbook keyboard backlight | `tuxedo-drivers` is DKMS and not in stonking |
| Apple T2 | an out-of-tree kernel and a pacman repository |
| FRED on Panther Lake (`intel/fred.sh`, the `fred=on` kernel parameter that `install/hardware/all.sh` added through Limine drop-ins) | `CONFIG_X86_FRED=y` and mainline's default is on, so `fred=on` changes nothing |
| MacBook SPI keyboard DKMS (`macbook12-spi-driver-dkms`) | Ubuntu's kernel has the driver as signed modules |
| Apple-style F-keys (`fix-fkeys.sh`, `hid_apple fnmode=2`) | a preference, not a fix for a device: it makes the top row send F1 to F12 (brightness and volume only with Fn) on every keyboard the driver handles, genuine Apple keyboards included; Omarchy wants it for Apple-layout keyboards such as Lofree's, and the kernel already sends F1 to F12 first on the clones it recognizes (Keychron, Epomaker and others) |

## Packages dropped from the base list

Omarchy's `install/omarchy-base.packages` (v4.0.4) names 97 packages that branch `oaxaca`'s list did not have when the audit was written. Branch `oaxaca`'s commits that removed them, `ef4c9211` ("Port Omarchy v4.0.4 to Ubuntu") and `c304e943` ("Trim pre-installed software"), have empty message bodies; the recorded reasons are the comments in branch `oaxaca`'s package list and docs/6, "Core and apps" and choice 15 ("nothing of Omarchy's taste"). Neither the plan nor the policy has a rule about what to preinstall, so the trim rested on choice 15 alone.

### Renamed for Ubuntu or provided another way (no loss)

| Omarchy's package (Arch) | On Oaxaca |
|---|---|
| avahi | `avahi-daemon` |
| bluez-utils | `bluez`, `bluez-tools` |
| fcitx5-gtk, fcitx5-qt | `fcitx5-frontend-gtk3`, `-gtk4`, `-qt6` |
| fd | `fd-find` |
| gpu-screen-recorder | `gpu-screen-recorder-cli` |
| gvfs-mtp, gvfs-nfs, gvfs-smb | `gvfs-backends` |
| libvips | `libvips-tools` |
| nautilus-python | `python3-nautilus` |
| networkmanager | `network-manager` |
| noto-fonts, -cjk, -emoji | `fonts-noto-core`, `-cjk`, `-color-emoji` |
| nss-mdns | `libnss-mdns` |
| nvim | `neovim` |
| python-gobject | `python3-gi` |
| qt6-imageformats | `qt6-image-formats-plugins` |
| sushi | `gnome-sushi` |
| tesseract, tesseract-data-eng | `tesseract-ocr`, `tesseract-ocr-eng` |
| tldr | `tealdeer` |
| woff2-font-awesome | `fonts-font-awesome` |
| yaru-icon-theme | `yaru-theme-icon` |
| zbar | `zbar-tools` |
| libsecret | `libsecret-1-0` (Arch's `secret-tool` is lost; low value) |
| libyaml | `libyaml-0-2` |
| asdcontrol, hyprland-preview-share-picker, localsend, ffmpegthumbnailer, pamixer | the distro's desktop packages |
| hyprland, quickshell, sddm, uwsm, gnome-keyring, wireplumber, xdg-desktop-portal-gtk, -hyprland | the distro's session packages |
| ttf-ia-writer, ttf-jetbrains-mono-nerd-basic | `oaxaca-fonts` |
| chromium | the xtradeb PPA's build, preinstalled |
| evince | Papers (stonking's evince is an alpha) |

### Justified

| Package | Why |
|---|---|
| expac, fakeroot, pacman-contrib, yay | pacman and AUR tooling |
| kernel-modules-hook | an Arch pacman hook; Ubuntu keeps old kernel packages installed |
| inetutils | `hostname` and `iputils-ping` cover what is used |
| tzupdate | not in stonking; Calamares guesses the timezone itself |
| ufw-docker | not in stonking, and not needed for what Oaxaca offers: ufw-docker works around Docker Engine's own firewall rules on the host, which Docker's "Packet filtering and firewalls" page says divert published ports "before it reaches the `INPUT` and `OUTPUT` chains that ufw uses"; Omarchy's Docker Engine stays out (choice 71). Docker Desktop (choice 85) does not have that problem: Docker's "Networking on Docker Desktop" page (read 2026-10-17) says Docker Desktop "runs the Docker Engine inside a lightweight Linux virtual machine", that for a published port its "backend process listens on the specified host port" and forwards the connection into the VM, and that "Host firewalls can permit or deny inbound connections"; its how-tos page adds that the `docker0` bridge "is actually within the virtual machine". A published port is therefore an ordinary listening socket on the host, which ufw filters like any other; not yet tested on Oaxaca |
| aether | Omarchy's theme designer; not in stonking, and its repository has no licence, so it cannot be redistributed |
| python-poetry-core | nothing uses it (the list's recorded reason, "dev-env installs them via mise", is wrong: dev-env does not) |
| dotnet-runtime | Omarchy shipped it for Pinta; justified only if Pinta comes from Flathub, which bundles .NET (the recorded reason is wrong too) |
| qemu-user-static-binfmt | for multi-architecture builds with Omarchy's Docker Engine, which stays out (docs/6 choice 71) |
| ruby | Omarchy ships a base Ruby on purpose (Omarchy commit `b7989ac8`); the distro's maintainer chose not to restore it (2026-10-16, docs/6 choice 71) |
| Pinta, Moonlight | Omarchy's preinstalled apps (Flathub here); the distro's maintainer chose not to restore them (2026-10-16, docs/6 choice 71) |
| LibreOffice (preinstalled) | the distro's maintainer chose not to restore it (2026-10-16, docs/6 choice 71); Install > Productivity > LibreOffice installs Canonical's snap on demand. The menu entry used Flathub's build first (The Document Foundation's, 2026-10-14) and moved to the Snap Store on 2026-10-15 because, on the laptop, Flathub's build drew most toolbar icons nearly invisible on the dark theme and opened its Save dialog larger than the screen; the snap showed neither (docs/6 choice 31) |
| omarchy-nvim, with lua5.1, luarocks and tree-sitter-cli | Omarchy's LazyVim configuration for Neovim; the distro's maintainer chose not to restore it (2026-10-16, docs/6 choice 71); Neovim is preinstalled with its own defaults |
| libpq-dev, libmariadb-dev | headers for Rails' PostgreSQL and MySQL drivers in Omarchy's dev-env ruby; the distro's maintainer chose not to restore it (2026-10-16, docs/6 choice 71) |

## Features cut inside files branch `oaxaca` kept

| Feature | Where | What it did | Removed because | Checked facts | Verdict |
|---|---|---|---|---|---|
| RetroArch CRT shader and full core set | `bin/omarchy-install-gaming-retroarch` | CRT look, about 30 cores | in-file comment: no Ubuntu packages; the Online Updater fetches them | | **Justified** |
| Performance power profile on AC | `bin/omarchy-powerprofiles-set` | performance on AC | in-file comment (Legion fans; Ubuntu's default is balanced) | | **Justified** |
| Arch setup steps (theme-system.sh, pacman, module cleanup, service enables) | `install/config/*`, `install/post-install/all.sh`, `enable-services.sh` | Arch-specific setup | docs/6, choice 13 | | **Justified** |
| Emacs daemon theme integration | `bin/omarchy-install-editor-emacs` | themed Emacs | Omarchy's own AUR package | | **Justified** |
| umu-launcher, wine-staging for Lutris | `bin/omarchy-install-gaming-lutris` | Proton runner | in-file comment | not in stonking | **Justified** |
| Package cache keeps two versions | `omarchy-update-pkg-prune` | offline downgrade | in-file comment | | **Justified** |
| Update conflict handler, keyring, AUR steps, stable-channel downgrade | `omarchy-update*`, `omarchy-reinstall-pkgs` | pacman-only | docs/6 | | **Justified** |

## Tests

On 2026-10-16 the 62 shell test files that failed on this branch were sorted (`PORT.md`, "Tests"): a test of something branch `oaxaca` deleted was deleted, a test of Arch behavior in a script branch `oaxaca` kept was rewritten for the Ubuntu behavior of branch `oaxaca`. All of these are **Justified**: each tested a removal recorded above or in `migrations/README.md`.

Deleted test files, each with what it tested and the commit on branch `oaxaca` that deleted it (tests that came back with their feature are listed in [Restored](#restored)). The rows for `c304e943` (Trim pre-installed software) and `4b680c26` (Remove features we provide through Ubuntu) are tests those two commits deleted with their features on 2026-10-10, before the sort; they were added to this table on 2026-10-19:

| Test file | What it tested | Deleted by |
|---|---|---|
| `battlenet-test.sh` | the Battle.net installer and launcher | `ef4c9211` (Port Omarchy v4.0.4 to Ubuntu) |
| `copy-url-shortcut-migration-test.sh` | migration `1786643346` | `46dc3cdc` (Handle migrations) |
| `hermes-cli-migration-test.sh` | migration `1787760281` | `46dc3cdc` |
| `hermes-skills-migration-test.sh` | migration `1787843905` | `46dc3cdc` |
| `hermes-skin-migration-test.sh` | migration `1788619462` | `46dc3cdc` |
| `legacy-power-udev-rules-migration-test.sh` | migration `1788102906` | `46dc3cdc` |
| `limine-cmdline-migration-test.sh`, `limine-defaults-test.sh` | Limine's defaults (`etc/limine-entry-tool.d/`) and migration `1786482992` | `ef4c9211`, `46dc3cdc` |
| `nvidia-kms-hook-test.sh` | the mkinitcpio hook file `etc/mkinitcpio.conf.d/omarchy_hooks.conf` | `ef4c9211` |
| `retired-installer-artifacts-migration-test.sh` | migration `1788025225` | `46dc3cdc` |
| `security-fido2-migration-test.sh` | migration `1787494718` | `46dc3cdc` |
| `snapper-timeline-leak-test.sh` | migration `1784809452` (Snapper) | `46dc3cdc` |
| `t2-hardware-test.sh` | the Apple T2 setup (`install/hardware/apple/fix-t2.sh`) and migrations `1785944594`, `1786137597` | `ef4c9211`, `46dc3cdc` |
| `t3code-install-test.sh` | the T3 Code installer and remover | `ef4c9211` |
| `terminal-keybinding-migration-test.sh` | migration `1780057136` (Shift+Enter in terminals; the shipped terminal configurations already have the bindings) | `46dc3cdc` |
| `update-pacman-guard-test.sh` | `omarchy-update-pacman-guard` | `ef4c9211` |
| `zram-migration-test.sh` | migration `1785013000` | `46dc3cdc` |
| `provisioning-groups-test.sh` | the groups `install/config/docker.sh` and `browser-policy.sh` recorded for Omarchy's deferred provisioning; `docker.sh` was deleted with Docker (docs/6 choice 71), and the factory reset's own group handling is tested in `factory-reset-test.sh` | 2026-10-17 |
| `launch-openclaw-test.sh`, `openclaw-onboard-test.sh` | `omarchy-launch-openclaw` and `omarchy-openclaw-onboard`, removed with OpenClaw (docs/6 choice 73) | 2026-10-16 |
| `docker-group-migration-test.sh` | migration `1787580187` (takes the user out of the docker group) and `omarchy-remove-security-sudoless-docker`, deleted with Docker Engine (above) | `c304e943` (Trim pre-installed software) |
| `sudo-docker-test.sh` | `omarchy-sudo-docker`, which tells Omarchy's Docker commands whether to prefix `sudo`; deleted with Docker Engine (above) | `c304e943` |
| `sudoless-docker-toggle-test.sh` | `omarchy-setup-security-sudoless-docker` and `omarchy-remove-security-sudoless-docker`, deleted with Docker Engine (above) | `c304e943` |
| `sudoless-docker-posture-test.sh` | that the factory reset's `user_groups` never grants docker and keeps input only with ydotool, with Arch's `pacman -Qq` stubbed, and that `omarchy-upgrade-to-quattro` (Upgrade to Quattro, above) never grants docker; the `user_groups` cases, rewritten for branch `oaxaca`'s `omarchy-provision-owner`, are in `factory-reset-test.sh` | `c304e943` |
| `preinstalls-test.sh` | that `omarchy-install-preinstalls` and `omarchy-remove-preinstalls` cover the same packages, all in `install/omarchy-base.packages`; deleted with the preinstalls toggle (above) | `c304e943` |
| `tmux-alert-removal-migration-test.sh` | migration `1785189600`, which removed Omarchy's tmux alert by restoring the shipped tmux configuration and reloading tmux once | `c304e943` |
| `windows-vm-test.sh`, `windows-vm-compose-test.sh` | `omarchy-windows-vm` and its Docker Compose file writer; deleted with the Windows VM (above) | `c304e943` |
| `dns-sudoers-test.sh` | the sudoers rule `etc/sudoers.d/omarchy-dns` and `omarchy-dns`'s use of it; branch `oaxaca`'s `omarchy-dns` sets DNS as the user through nmcli and D-Bus with no sudoers rule (The DNS and timezone sudoers rules, above), and the distro's boot test checks the DNS helper in a running system (`dns provider`, `dns reset`, `dns sudoers rule: 0`) | `4b680c26` (Remove features we provide through Ubuntu) |
| `network-manager-transition-test.sh` | that `omarchy-dns` no longer restarts systemd-networkd, `install/hardware/network.sh`'s removal of archinstall's systemd-networkd state, and migration `1782002156`; Ubuntu's desktop has no networkd state to retire, and the distro's boot test covers `omarchy-dns` | `4b680c26` |

Test cases deleted from files that stay: the OpenClaw cases in `default-agent-test.sh` (the launcher branch) and `remove-ai-test.sh` (the remover), and the `omarchy-install-font` cases in `desktop-entry-launch-test.sh` (2026-10-16, docs/6 choices 72 and 73); Bluetooth's `bt-agent.service` (`4b680c26`); migrations `1787515927`, `1787815267`, `1788724825`, `1785617047`, `1788577553`, `1785846769` (`46dc3cdc`); `omarchy-remove-preinstalls` (`c304e943`); the OpenClaw installer, the Zed and Heroic installers, Omarchy's CUPS hardening, the update's file- and package-conflict handler and its keyring and AUR steps, the hibernation setup, Remove > AI, and the omarchy-dev package channel (all `ef4c9211`); in `test/cli`, the check that `omarchy-install-gaming-gpu-lib32` keeps its hyphenated route, deleted with that script by `ef4c9211` (`omarchy-install-32bit-graphics` replaces it, hidden; the Xbox and GeForce NOW checks still cover hyphenated routes).

## Broken references and leftovers

Things on branch `oaxaca` that call something deleted, or ship without the feature they served. Fixed ones are in [Restored](#restored); the one left is `install/omarchy-other.packages` (Arch package names, read by nothing). (`omarchy-theme-set-t3code`, listed here before, is called by `omarchy-theme-set` and themes T3 Code when it is installed another way, as Helix's template does for Helix.)

## Restored

Every feature added back since the audit, with the choice in docs/6 that records the reason it holds on Ubuntu.

| Feature | What came back | Choice |
|---|---|---|
| Firewall | ufw on for the next boot, LocalSend's port 53317 allowed, Ubuntu's policies (deny incoming), no Docker rules; `install/config/firewall.sh` | 40 |
| Wi-Fi power save off | Omarchy's `etc/NetworkManager/conf.d/omarchy-wifi-powersave.conf` (`wifi.powersave = 2`), over Ubuntu's `wifi.powersave = 3`: link drops on Intel BE200/BE211 firmware | 42 |
| Tools kept files call | ttfx (built in the distro's apt repository) for the screensaver; inxi for the debug report; starship, eza and zoxide for the prompt and the `ls`, `lt` and `cd` aliases; btop (with Super+Ctrl+T and theme sync) and lazygit with Omarchy's configurations for the agent skill. Tensaku's two callers (`omarchy-clipboard-open`, imv's Ctrl+E) moved to swappy instead, which replaced Tensaku on purpose (choice 29) | 43 |
| Hyprland's reload guard around upgrades | `oaxaca-config`'s preinst pauses, its postinst resumes (Omarchy's libalpm hooks, for dpkg) | 44 |
| systemd-oomd scope | Omarchy's `app.slice` drop-in, plus `user@.service` set to `auto`, so the compositor is not a kill candidate | 45 |
| SSH keepalive | `ServerAliveInterval 15`, `ServerAliveCountMax 3`, `ConnectTimeout 10` as a package file in `etc/ssh/ssh_config.d/`, for the kept `ssh-reconnect` | 46 |
| Basic tools | unzip, GNOME Disks, GNOME Calculator in place of Omacalc (Super+Ctrl+Q, the Calculator key); `oaxaca-desktop-apps` dropped | 47 |
| Share > Receive, Install > Service > Chromium Account | Omarchy's two menu lines | 49 |
| `ic`, `ix`, `icx` aliases | `tdl c`, `tdl cx`, `tdl c cx` | 50 |
| The Download Video host's test | `test/shell.d/chromium-ytdlp-test.sh`, unchanged from v4.0.4 (26 cases), on 2026-10-19; the host (`omarchy-chromium-ytdlp-host`) and its installer came back on 2026-10-14 without it | 20 |
| 1Password's Chromium extension | written and removed with 1Password | 52 |
| Fingerprint skipped while the lid is closed | branch `oaxaca`'s own pam-auth-update profile, `omarchy-fprintd`: Ubuntu's line with Omarchy's `pam_exec` gate in front | 53 |
| DNS for networks joined later | NetworkManager's global DNS over D-Bus as well as the profiles, granted by a polkit rule | 54 |
| ASUS Panther Lake display options | `xe.enable_dpcd_backlight=1` (B9406, UX5406AA) and `xe.enable_panel_replay=0` (B9406) in `/etc/modprobe.d`, on the same DMI match; need on Ubuntu not verified | 55 |
| Intel video acceleration | `libmfx-gen1.2` (Quick Sync) or `i965-va-driver` (GMA-era GPUs), by GPU, at install | 56 |
| BCM4331 Wi-Fi firmware | `firmware-b43-installer` on that PCI id (multiverse; its postinst downloads the firmware from a third party's GitHub release at install) | 57 |
| The BCM4360's Wi-Fi driver | `broadcom-sta-dkms` on a Mac with that PCI id; under Secure Boot the first login walks the user through enrolling its signing key | 113 |
| inotify watch limit | `fs.inotify.max_user_watches=524288` over localsearch's 65536 | 58 |
| whois | in the base list | 59 |
| Wi-Fi 7 off on the Intel BE200 and BE211 | `fix-wifi7-eht.sh` as Omarchy has it; `oaxaca-config`'s postinst adds the file once to systems installed without it | 60 |
| Surface keyboard at the disk encryption passphrase prompt | an initramfs-tools hook that adds `surface_aggregator_hub`, the one of Omarchy's ten modules Ubuntu's initramfs lacks | 63 |
| MacBook8,1 SPI keyboard at the same prompt | an initramfs-tools hook that adds `spi-pxa2xx-pci`, the one module Ubuntu's initramfs lacks | 64 |
| Intel IPU7 camera (partial) | libcamera, its GStreamer element and its PipeWire plugin on the OV08X40 match; Ubuntu's kernel has the drivers and firmware | 65 |
| Factory reset | Setup > Reset Computer on btrfs installs: `omarchy-system-factory-reset`, `-factory-reset-finish`, `omarchy-provision-owner` and `install/provisioning/` (the form and the two units), rewritten for GRUB, initramfs-tools and Ubuntu's accounts; the installer takes `@factory` (the distro's docs/7 choice 52) instead of Omarchy's ISO. `setup-form-test.sh` passes again; `factory-reset-test.sh` is new | 87 |
| Dell XPS haptic touchpad | `packages/dell-xps-touchpad-haptics` in the build repository, installed on the detector's match; Hardware > Touchpad Haptics | 66 |
| Framework 16 keyboard lighting | `packages/qmk-hid` in the build repository, installed by `framework16.sh` | 67 |
| ASUS ROG tools and the Hybrid GPU toggle | `packages/asusctl` (6.5.0, from `github.com/OpenGamingCollective/asusctl`) and `packages/supergfxctl` (5.2.7); `asus-rog.sh`, `omarchy-hw-hybrid-gpu`, `omarchy-toggle-hybrid-gpu`, `force-igpu`, the start delay and their tests (`hw-hybrid-gpu-test.sh`, `hybrid-gpu-test.sh`); Hybrid GPU shows only on ASUS ROG laptops with two GPUs, and the scripts call `gnutimeout` | 68 |
| mise | preinstalled from mise's own apt repository (`mise.jdx.dev/deb`) by the distro's image build, so apt updates it, as Omarchy preinstalls it; branch `oaxaca`'s own menu entry and on-demand installer (`omarchy-mise-ensure`) are gone, so the commands that use mise are Omarchy's again | 69 |
| A disk usage tool | Disktree, Omarchy v4.5.0's graphical disk treemap in place of dua-cli and its Disk Usage launcher, from the distro's apt repository (`packages/disktree`); Omarchy's migration `1791345484` removes the Disk Usage launcher from users' homes | 70 |
| Heroic Games Launcher | Install and Remove > Gaming > Heroic Launcher, Omarchy's menu lines, from Flathub's verified `com.heroicgameslauncher.hgl` instead of Omarchy's repository; the remover deletes the app's data and `~/Games/Heroic`, as Omarchy's does | 75 |
| Minecraft | Install and Remove > Gaming > Minecraft, Omarchy's menu lines and remover; the installer downloads Mojang's own `Minecraft.deb` and installs it with apt, after the distro's `oaxaca-gdk-pixbuf-compat`, which provides the GdkPixbuf library's old package name that Mojang's package still depends on and Ubuntu no longer provides | 76 |
| NordVPN and Bitwarden | Install > Service > NordVPN and > Bitwarden, Omarchy's menu lines, from the vendors' own snaps (`nordvpn`, publisher NordVPN; `bitwarden`, publisher 8bit Solutions LLC, Bitwarden's company; both verified on the Snap Store; Omarchy's Bitwarden CLI is left out) instead of the AUR; Remove > Snap removes them, as Omarchy's general remove does | 77 |
| `tcp_mtu_probing=1` | Omarchy's `etc/sysctl.d/99-omarchy-sysctl.conf` with only its MTU probing line, so connections recover on networks that drop path-MTU messages | 79 |
| herdr and cliamp | Install and Remove > Development > Herdr and > Service > cliamp, installed per user through mise (`mise use -g`, both in mise's registry, from their own release binaries); Omarchy's bindings (Super+Ctrl+Return, Super+Ctrl+K, Super+Shift+Alt+M) and the `h` alias, and the kept herdr helpers are used again | 80 |
| Learn > Herdr | Omarchy's menu line, which lists herdr's key bindings (`omarchy-menu-herdr-keybindings`), shown only when herdr is installed | 80 |
| Wireless regulatory domain | `install/hardware/set-wireless-regdom.sh`: the country of the timezone chosen at install, written as `options cfg80211 ieee80211_regdom=XX` to `/etc/modprobe.d/omarchy-wireless-regdom.conf` instead of Arch's `/etc/conf.d/wireless-regdom`; a Wi-Fi card that manages its own regulatory domain, such as Intel's, ignores it | 82 |
| OBS Studio | Install and Remove > Productivity > OBS Studio, from Flathub's `com.obsproject.Studio`, one of the OBS project's two official channels (its PPA has no build for this Ubuntu release); Omarchy preinstalls it, Oaxaca offers it instead. Omarchy's window rule for `com.obsproject.Studio` was kept and matches the Flatpak | 83 |
| Xournal++ and Kdenlive | Install and Remove > Productivity > Xournal++ and > Kdenlive, from Flathub's `com.github.xournalpp.xournalpp` (verified, the Xournal++ team's) and `org.kde.kdenlive` (verified, KDE's), each an official channel its project names; Omarchy preinstalls both, Oaxaca offers them instead. Omarchy's `config/xournalpp/settings.xml` (dark mode forced) is not restored; Omarchy's window rule for `org.kde.kdenlive` was kept and matches the Flatpak | 84 |
| Docker, as Docker Desktop | Install and Remove > Development > Docker Desktop, following Docker's "Install Docker Desktop on Ubuntu" page: gnome-terminal from Ubuntu's universe component (the page asks for it outside GNOME), Docker's apt repository (`download.docker.com/linux/ubuntu`, stonking suite, stable component) for the `docker-ce-cli` dependency, Docker's `docker-desktop-amd64.deb` installed with apt, and the user added to the kvm group; the remover follows Docker's uninstall page and drops Docker's repository unless Docker Engine (`docker-ce`) is installed. Omarchy's own Docker (preinstalled Docker Engine, its daemon setup, sudoless Docker, the Docker databases, the Docker TUI) stays out (choice 71) | 85 |
| Omarchy's AUR commands, as stand-ins | `omarchy-pkg-aur-add` and `-install` say that the distro installs software with apt and change nothing, and `-accessible` answers no, so plugins written for Omarchy that call them fail clearly; part of the compatibility with Omarchy's plugins and themes, with the `omarchy-*` links, the kept internal names, and stand-ins for `pacman`, `yay`, `paru` and `makepkg` | 86 |
| The PATH for `ssh host command` | `install/config/ssh-command-path.sh` appends mise's shims and `~/.local/bin` to PAM's PATH in `/etc/security/pam_env.conf` (`PATH DEFAULT=${PATH}:...`, after Ubuntu's PATH from `/etc/environment`, where Omarchy's line set a PATH without `/usr/sbin`, `/sbin` and `/bin`), so commands run over SSH find the tools installed through mise; `oaxaca-config`'s postinst adds the line once on existing installs | 91 |
| Obsidian | Install and Remove > Productivity > Obsidian, from Obsidian's own snap (`obsidian`, publisher `obsidianmd`, classic confinement), one of the Linux downloads Obsidian's site links; Super+Shift+O (`omarchy-launch-obsidian`: Obsidian's window, the snap, or its installer) and the theme sync (`omarchy-theme-set-obsidian`, in `omarchy-theme-set`'s list again). Omarchy preinstalls it, Oaxaca offers it instead. `config/obsidian/user-flags.conf` stays out: the Arch package's wrapper reads it, and the snap has no such wrapper | 97 |
| Learn > Omarchy | `learn.omarchy`, as in Omarchy's menu; the build points it at the distro's manual site (`DISTRO_MANUAL_URL`, through `port/rename.sh`), where the manual from this branch's `manual/` is published with Oaxaca's notes, so the label reads Learn > Oaxaca | 102 |
| The FIDO2 key and the fingerprint reader for sudo and polkit only | the first line of branch `oaxaca`'s `omarchy-u2f` and `omarchy-fprintd` pam-auth-update profiles skips the key and the reader for every service except `sudo`, `sudo-i` and `polkit-1`, the services Omarchy's scripts edit, so the login screen keeps asking for the password | 103 |

## Left out of the merge of Omarchy v4.0.6

The branch merged Omarchy's `v4.0.6` tag on 2026-10-22: the 49 commits from `v4.0.4`, through
`v4.0.5`. These parts of them are not on the branch, each for the reason given:

| What | Omarchy's commits | Why it is left out |
|---|---|---|
| Hermes installed through Hermes Desktop's installer into `~/.hermes`, and the migration that retires the Hermes mise built | `4fd781d5`, `c13da44c` | The new `omarchy-install-hermes-cli` installs Omarchy's Arch package `hermes-desktop` and runs its `/usr/share/hermes-desktop/install.sh`; neither exists for Ubuntu, so choosing Hermes as the default agent would fail, and the migration would remove the Hermes that works. The branch keeps v4.0.4's Hermes through mise (`omarchy-install-hermes-cli`, `omarchy-default-agent`, `omarchy-agent`, `omarchy-theme-set-hermes`, `install/user/mise.sh`, `manual/17-ai.md` and their tests as they were). |
| OpenClaw's move to a self-updating install, and its migrations | `c13da44c`, `907f1868`, `237f1b40` | Branch `oaxaca` removed OpenClaw. |
| Omarchy's package repository priority, the keyring refresh, the Limine console fix and the non-Latin `vconsole.conf` initramfs fix, with their migrations and tests | `e4ba01a7`, `551f35f0`, `27743133`, `92299248`, `048f9220`, `8864d97e`, `1ee5ebac` | pacman, Limine and mkinitcpio, which Ubuntu does not use. |
| The Dell XPS 13 Panther Lake (DX13260) speaker firmware | `2846a7da`, `09b4d4a2` | `linux-firmware-cirrus-dx13260` is Omarchy's own package; Ubuntu's archive has no package of that name, so the install, and the migration with it, would fail. |
| The Apple T2 firmware fetcher | `1c42580e` | Branch `oaxaca` removed `install/hardware/apple/fix-t2.sh`. |
| The remote Neovim clipboard repair | `2b9ed8ca` | The repaired file comes from Omarchy's Neovim configuration, `omarchy-nvim`, which Oaxaca does not install. |
| The RetroArch database in the remove list | `9f4d40a8` | Ubuntu has no `libretro-database` package. |

Changed on the way in, rather than left out:

- **The account scrub of a factory reset** (`4b7bb8f3`): branch `oaxaca`'s own `scrub_accounts_and_identity` takes Omarchy's two fixes, replacing root's password hash instead of only locking it, and deleting the backups of the account files (`/etc/shadow-` and the others) that keep removed users' hashes.
- **The SSH firewall cleanup** (`afcea4ba`): Ubuntu's `openssh-server` names its ufw app profile `OpenSSH`, not `SSH`, and the two app-profile deletions tolerate a missing profile.
- **The hybrid NVIDIA video fix** (`77d5ab8d`): `nvidia.lua` keeps branch `oaxaca`'s `OMARCHY_GPU_OFFLOAD` guard around Omarchy's display-GPU check, and the migration asks for a reboot only in a session without that variable.
- **Browser launching** (`3d1d4567`, `652e8c48`, `94a8fbc2`): `omarchy-launch-webapp` keeps branch `oaxaca`'s fallback to any installed Chromium-family browser around Omarchy's handoff to the running browser; `omarchy-remove-browser` keeps branch `oaxaca`'s browsers and deletes the new `omarchy.json` policy file with each.
- **The `--` before package names** (`aeb551cf`): branch `oaxaca`'s `apt-get install` and `dpkg-query` calls take it, and `command-operand-boundaries-test.sh` checks them instead of pacman and yay.
- **The mise PATH fix** (`6ae40920`) was already on the branch, taken ahead of the merge; its migration keeps branch `oaxaca`'s check for a missing mise.

## Left out of the merge of Omarchy v4.5.0

The branch merged Omarchy's `v4.5.0` tag in November 2026. These parts of it are not on the branch, each for the reason given:

| What | Why it is left out |
|---|---|
| Omasnap, Omarchy's screenshot tool and its scroll capture | The distro's maintainer keeps swappy (docs/6, choice 29). |
| Signed, Monologue, Omacut and Hype, with Omacut's Cut button on recording and download notifications | The distro's maintainer left them out; Xournal++, OBS Studio and Kdenlive stay as Flathub entries. |
| Superwhisper preinstalled, its first-login setup and Setup > Defaults > Dictation | Its vendor grants no license to redistribute it, so Install > AI > Dictation downloads it from the vendor, through `omarchy-superwhisper`. It starts on Cloud, as in Omarchy. |
| Voxtype | The distro's maintainer left it out: its package, installer, adapter, configuration and the bar's Dictate indicator. |
| Holding Right Alt to dictate | The binding takes Right Alt from layouts that use it as AltGr (Omarchy's issue #17423); Alt + Space toggles dictation. |
| The Install entries for Claude Desktop, Amp Desktop, Microsoft 365, Slack and Notion, with their Remove entries | The distro's maintainer left them out. |
| Omarchy's Shift + Caps Lock compose key (`etc/xkb`) | A layout works as it does on any other system (docs/6, choice 90). |
| The compiler and Qt additions to Omarchy's package list beyond docs/6's choice 106, and `vi` | The distro's maintainer left them out. |
| Apple Silicon, ARM, Snapdragon, NVIDIA N1X and DGX Spark support, and the Dell XPS 13 Panther Lake and ASUS ProArt P14 audio packages | The distro builds for amd64, and Ubuntu's archive has none of these packages. |
| Limine, the kernel menu (Update > Kernel), release channels, `omarchy-update-pacman`, `omarchy-update-boot` and the keyring refresh | Arch tools; the distro boots with GRUB and updates with apt. |
| The menu's cached list of installed packages | The cache reads pacman's database; branch `oaxaca`'s prelude asks `dpkg-query`. |
| Sudoless Docker and Lazydocker | Docker is not preinstalled (docs/6, choice 71). |
| OpenClaw, T3 Code and Hermes Desktop installers and removers | Branch `oaxaca` removed them (see the commands section above). |
| `ntp.omarchy.org` and Omarchy's connectivity endpoint | The distro's maintainer keeps Ubuntu's defaults for the clock and the connectivity check. |
| The migrations for all of the above, and for machines no Oaxaca install ever was | `migrations/README.md` |

Tests of those features are gone with them, including whole files for removed scripts and migrations, and cases inside `dictation`, `tray`, `menu-guards`, `first-run`, `locate`, `luks-rekey-journal`, `luks-parent-detection`, `hardware-quirks`, `default-apps`, `release-ai-port` and `security-fingerprint-remove`.

Changed on the way in, rather than left out:

- **Keyboard layouts:** Setup > Typing > Keyboard Layouts is Omarchy's picker, in place of branch `oaxaca`'s. It saves layouts and variants to `~/.config/omarchy/keyboard-layouts`, and `default/hypr/keyboard.lua` and `default/input-methods/configure.py` read the system's layout from `/etc/default/keyboard`. The model and options stay the system's, so a switching key saved by branch `oaxaca`'s picker no longer applies; a migration moves the layouts.
- **Dictation:** `omarchy-install-dictation-superwhisper` asks first, because its package downloads Superwhisper from the vendor, and has no background mode, because Superwhisper is not preinstalled. A migration removes Voxtype from systems that have it and leaves the user's settings and models.
- **Captive portal:** the network panel opens `http://connectivity-check.ubuntu.com/`, the address that Ubuntu's `network-manager-config-connectivity-ubuntu`, preinstalled, turns NetworkManager's check on against.

## Left out of the merge of Omarchy v4.6.0

Branch `oaxaca` of `santisbon/omarchy` merged Omarchy's `v4.6.0` tag (commit `1b37ae97`) on 2026-12-05. Omarchy cut `v4.5.0` on a release branch, so `v4.6.0` does not descend from it; the merge base is `958254e92`. These parts of `v4.6.0` are not on branch `oaxaca`, each for the reason given:

| What | Why it is left out |
|---|---|
| The greetd login screen, the boot splash drawn by sway and Quickshell in the initramfs, and the disk-password prompt it draws | The distro's maintainer keeps SDDM and Plymouth. The splash is an mkinitcpio hook, and its multi-GPU drawing needs Omarchy's patched wlroots. |
| Setup > Security > Passwordless Login | It is built on greetd's autologin and the initramfs splash. |
| systemd-boot, `omarchy-boot-secure` (Secure Boot with Omarchy's own keys) and booting into a snapshot | The distro boots Ubuntu's shim, GRUB and signed kernel, which already work under Secure Boot with the factory keys. |
| Omarchy's kernel and its prebuilt modules (NVIDIA, IPU7, v4l2loopback, OpenRazer, xpadneo) | The distro runs Ubuntu's signed kernel. v4l2loopback comes from Ubuntu's signed `linux-modules-v4l2loopback-generic`, and OpenRazer and FaceTime HD install as DKMS, with the signing key's enrollment presented step by step under Secure Boot (docs/1, section 5). |
| Apple Silicon, Snapdragon, NVIDIA N1X, DGX Spark, RTX Spark and Raspberry Pi support | The distro builds for amd64. |
| The MacBookPro16,1 GPU order fix | It needs patch 2009 of Omarchy's `linux-t2` kernel; T2 Macs are left out (see the commands section above). |
| The China edition: Setup > Region > Edition, its key bindings, launchers, mirrors and font | The distro's maintainer left it out. |
| Omaview, in place of imv and mpv | The distro's maintainer keeps imv and mpv. |
| Plain as the default editor | The distro's maintainer keeps nano as the default; Setup > Defaults > Editor opens text files in the chosen editor. |
| Ladybird, Hex dictation and WeChat | The distro's maintainer left them out. |
| Herdr Desktop and Antigravity Desktop under Install > AI | The distro's maintainer left them out; agent command-line tools install through mise. |
| The Basecamp, HEY, Hunk and GitHub command-line tools under Install > CLI, and `omarchy-pkg-add-curated` | They install from Omarchy's package repository through pacman. Install > CLI holds Cloudflare's `cf`, through mise; GitHub CLI stays under Install > Development. |
| The full-screen fingerprint enrollment panel | Its backend installs `libfprint-git` with pacman and edits PAM files with sed. Setup > Security > Fingerprint stays the terminal flow. A candidate to add, on Ubuntu's fprintd and `pam-auth-update`. |
| The native Wayland screensaver, `omarchy-screensaver` | The distro's maintainer keeps the terminal screensaver. |
| Swap tuning for zram in `99-omarchy-sysctl.conf` and `install/hardware/low-memory.sh` | The distro swaps to disk, not zram; `99-omarchy-desktop.conf` ships. |
| Bluetooth device privacy | Deferred with the Xbox controller driver (xpadneo), which it serves. |
| Replacements of `ufw.service` and `systemd-user-sessions.service`, the `ldconfig.service` drop-in and the 2-second stop timeout for user services | The distro keeps Ubuntu's units and timeouts. |
| Omarchy's CI: the QEMU image, its workflows and the oligarchy tests | They build and test an Arch image. |
| The one-time offer to switch from Chromium to Google Chrome | Chromium stays the default browser (docs/6, choice 3). |
| The owner setup's agreement screen, automatic computer name, region step and translated forms | The distro's maintainer left them out; the owner setup is drawn in kmscon. |
| The ChatGPT and Netflix web-app launchers | Web-app launchers were removed (see the commands section above). |
| The Claude browser extension installed on Claude sign-in, with its sudoers rule | The distro's maintainer left it out. |
| `Defaults lecture=never` for sudo | Ubuntu's default stays. |
| The board-data fallback for Qualcomm ath11k and ath12k Wi-Fi | The distro's maintainer left it out. |
| `qtengine-qt5`, the Qt 5 half of qtengine | The distro's maintainer left it out for now. A candidate to add. |
| Holding Right Alt to dictate | As at the merge of `v4.5.0`: the binding takes Right Alt from AltGr layouts. |
| Spotify as a web-app launcher | Install > Service > Spotify keeps installing Spotify from its vendor's apt repository. |
| The migration that sets `noatime` and `compress=zstd:1` on Btrfs | It rewrites only a literal `relatime` and `compress=zstd` or `compress=zstd:3`; the distro's installer writes `defaults,compress=zstd:1` (`packages/installer/calamares/modules/mount.conf` in `santisbon/oaxaca`), so it would change nothing. |
| The migrations for all of the above | `migrations/README.md` |

Changed on the way in, rather than left out:

- **Files (Folio):** Folio is the file manager in place of Nautilus. The `folio` package declares no conflict with Ubuntu's `nautilus`, as Omarchy's recipe declares none, and a user can install Nautilus as well; the upgrade to `folio` 0.8.5, whose D-Bus activation file had the same name as Nautilus's, removed Nautilus once (docs/6, choice 134). The Yaru icon theme goes too; GTK applications use Adwaita's icons.
- **Kernel parameters:** the GPU memory cap and the HP ZBook Ultra G3a fixes are module options in `/etc/modprobe.d` (docs/6, choice 55); the ZBook's `iommu.passthrough=1`, a kernel parameter, is a GRUB drop-in.
- **Local models:** podman, crun and NVIDIA's container toolkit come from Ubuntu; the engine is the distro's `oaxaca-local-ai` package.
- **Agent command-line tools:** Install > AI installs them through mise, not as packages.
- **The dictation migration** moves Superwhisper's own shortcut to Ctrl + Alt + Space.
- **Desktop memory protection:** the `MemoryLow` drop-ins are on; the `oomd.conf.d` part is not, as Ubuntu's systemd-oomd settings stay.

## Left out of the merge of Omarchy v4.6.1

Branch `oaxaca` of `santisbon/omarchy` merged Omarchy's `v4.6.1` tag (commit `9cf54d39`) on 2026-12-16. Omarchy cut `v4.6.1` from `v4.6.0` on a release branch, so the merge base is `v4.6.0`. These parts of `v4.6.1` are not on branch `oaxaca`, each for the reason given:

| What | Why it is left out |
|---|---|
| Fixes for NVIDIA N1x, Snapdragon and Raspberry Pi machines: the ASUS ProArt P16's speaker tuning and USB4 bus numbers, the Surface Laptop Ultra's GPU module order (`omarchy-n1x-gpu-modules`), the HP OmniBook 5's sleep wakeups, the HP OmniBook 3 16-ct0's unlock prompt, the Zenbook A16's NVMe link speed, the Vivobook S 14's LCD device tree and the Snapdragon X2 microcode | The distro builds for amd64. |
| The T2 Mac fan curve | T2 Macs are left out (see the commands section above). |
| The systemd-boot switch's GPT check and boot-order repair, and Setup > Security > Secure Boot's reboot into UEFI settings | The distro boots Ubuntu's shim, GRUB and signed kernel, and has neither the switch nor Omarchy's Secure Boot setup. |
| The greetd login screen's import of every SDDM autologin file | The distro keeps SDDM. |
| The Secure Boot notice of the Epic Games installer | Install > Gaming > Epic Games is out of the menu. |
| Pausing `archlinux-keyring-wkd-sync` during an update, and repairing pacman's keyring | The distro has no pacman keyring. |
| Linear buffers for GCN 1 to 4 AMD GPUs (`omarchy-hw-amd-gfx6-8`, `HYPRLAND_EGL_NO_MODIFIERS`) | They work around Mesa 26.3 and Chromium 158; stonking has Mesa 26.2.4-1ubuntu1 (checked on Launchpad 2026-12-16). A candidate to add once stonking has Mesa 26.3. |
| The `omarchy-splash` initramfs hook's stripped ICU stub | The distro keeps Plymouth. |
| Migrations `1792977340`, `1793143637`, `1796274360`, `1796347250`, `1796567651`, `1796583325`, `1796591343` and `1796627673`, and the changes to `1793685083`, `1795945139` and `1796247972` | They serve the machines and tools above, or call pacman or Limine (`migrations/README.md`). |

Changed on the way in, rather than left out:

- **The GPU memory cap:** `omarchy-apply-gpu-memory` raises the cap only when every AMD GPU is an APU. Omarchy's migration `1796559010` takes the raise back through `omarchy-boot-cmdline`; branch `oaxaca`'s `1797446998` deletes `/etc/modprobe.d/omarchy-gpu-memory.conf` and runs `update-initramfs -u` instead.
- **Lost sudo authorization during an update:** `omarchy-update` warns, notifies and asks for the password again at the next step that needs sudo, as Omarchy's does, at branch `oaxaca`'s own sudo steps: the apt upgrade, migrations, the orphan-package cleanup, service restarts, the Flatpak update (skipped when re-authentication fails) and the package-cache prune. The pause of `archlinux-keyring-wkd-sync` that comes with it in Omarchy is left out (see the table above).
