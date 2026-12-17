# The `oaxaca` branch

This branch is Omarchy ported from Arch Linux and pacman to Ubuntu and apt, for the distro
whose build repository is `santisbon/oaxaca`. It follows Omarchy's release tag named in that
repository's `distro.conf` (`OMARCHY_TAG`, `v4.6.1`). Each new Omarchy tag the distro adopts is
merged on a temporary branch that this branch then fast-forwards to, never rebased onto: this
branch's commit hashes are recorded in published package versions. What each merge left out is at
the end of `PORT-REMOVALS.md`.

## What the branch holds

- Every change to Omarchy's own files, as commits on top of the tag: scripts under `bin/`
  rewritten from pacman to apt, Arch-only scripts and files deleted, Ubuntu paths and names
  (PAM stacks, the `sudo` group, package names in `install/omarchy-base.packages`).
- `port/rename.sh`, the rename script. The branch keeps Omarchy's names (`omarchy-*` commands,
  `OMARCHY_PATH`, `/usr/share/omarchy`), so that a merge of the next Omarchy tag meets the
  same names on both sides. The distro's packaging copies the tree and runs the script on the
  copy with `DISTRO_ID` and `DISTRO_NAME` from `distro.conf`, which is what makes every command
  `oaxaca-*`, every path `/usr/share/oaxaca` and the Lua module `oaxaca`. Since 2026-10-17 the
  script keeps Omarchy's spelling for the names plugins and themes written for Omarchy use and
  users do not see (built-in plugin IDs such as `omarchy.clock`, `OMARCHY_*` variables, app IDs
  such as `org.omarchy.terminal`, a plugin manifest's `omarchy` section, the menu's entry keys,
  the icon font family `omarchy`), fails when any other "omarchy" is left, and the packaging
  adds `omarchy-*` links beside the commands (the distro's docs/6, choice 86). The script is not
  run on this checkout.
- `PORT.md`, this file.

Nothing here is a Debian package: `debian/` lives in `santisbon/oaxaca` under `packages/desktop/`,
whose `upstream` file names this repository and the ref to build, and whose `scripts/build.sh`
makes the orig tarball with `git archive` (or from a local checkout with `UPSTREAM_DIR=...` while
a change is being developed).

## Rules for a change

- Keep Omarchy's names in every file. Write `omarchy-foo`, `$OMARCHY_PATH`, `/usr/share/omarchy`;
  the rename script does the rest at build time. Where a script needs Omarchy's own name after
  the rename (to link or rewrite toward it), write it in two parts, `"omar""chy"`, as
  `bin/omarchy-compat-links` does; the rename leaves that alone.
- Keep Omarchy's script conventions (`# omarchy:summary=` headers, `omarchy-cmd-present`,
  `omarchy-notification-send`, `gum`).
- Start minimal and add, never install and remove: the branch carries Ubuntu's configuration plus
  the parts of Omarchy the desktop needs to run. An Omarchy feature beyond that comes back as a
  change written for Ubuntu, with its reason recorded as a choice in the build repository's
  `docs/6 - omarchy-port.md`; `PORT-REMOVALS.md` lists the candidates.
- Delete rather than stub: a script the distro cannot support is removed together with its menu
  entries and bindings, so that the menu never shows an entry that fails.
- Ubuntu facts in comments: when a package name, unit name or path differs from Arch, the comment
  says what was checked and where.

## The Applications

What the manual's "The Applications" chapters (`manual/15-terminal.md` to `manual/29-other-packages.md`, listed in `README.md`) describe, as branch `oaxaca` of `santisbon/omarchy` has it. Checked 2026-10-13 against the distro's installation image (its package list and files); the sources, including each Ubuntu package's archive component (main, universe, multiverse), checked 2026-10-14 against stonking's published packages on Launchpad and the scripts behind each menu entry; this branch's menu (`default/omarchy/omarchy-menu.jsonc`), Ubuntu's archive for the base series (stonking's package indexes), and, for what Omarchy shipped and offered, the `v4.0.4` tag's `install/omarchy-base.packages`, menu and `bin/omarchy-install-*` scripts. "Install > Package" is the menu's entry for any package in Ubuntu's archive; it installs the program without the configuration Omarchy shipped for it. "Install > Snap" searches the Snap Store and "Install > Flatpak" lists Flathub's applications, the same way; Remove > Snap and Remove > Flatpak list what those installed.

Ubuntu's archive is split into four components, which the table names for each package from it (Ubuntu's definitions, from `help.ubuntu.com/community/Repositories`, read 2026-10-14):

- **main**: "free and open-source applications that are free software, can be freely redistributed and are fully supported by Canonical."
- **universe**: "free and open-source applications that are maintained by the Ubuntu community."
- **restricted**: "close-source tools, codecs, and drivers" (here, NVIDIA's libraries).
- **multiverse**: "applications that do not meet all the requirements to be open source."

A PPA (Personal Package Archive) is an apt repository that a person or team publishes on Launchpad, Canonical's build and hosting service, outside Ubuntu's archive; Canonical does not maintain its packages.

| | Applications |
|---|---|
| **Preinstalled** | **Ubuntu's archive, main component:** Papers, the document viewer and the PDF default (since 2026-10-14; Omarchy ships Evince, which stonking has only as an alpha); nano, the default editor (since 2026-10-14); tmux (since 2026-10-14), with Omarchy's configuration (`~/.config/tmux/tmux.conf`), theme sync, Super+Alt+Return (the Work session) and Super+Alt+K (tmux's keybindings); since 2026-10-16: GNOME Calculator (Super+Shift+Q and the Calculator key, in place of Omarchy's Omacalc), GNOME Disks, unzip and whois<br><br>**mise's own apt repository** (`mise.jdx.dev/deb`, added by the distro's image build): mise<br><br>**Ubuntu's archive, universe component:** Foot (terminal); imv; mpv; Neovim (since 2026-10-14), without Omarchy's LazyVim configuration; Setup > Defaults > Editor makes Neovim the default; fzf, ripgrep, fd (fd-find), bat; Disktree, from the distro's repository (since 2026-11-05); tldr (Omarchy's Python client; here the tealdeer package, a Rust client that installs the same tldr command; since 2026-10-14, set to download its pages on first use); since 2026-10-16: btop (Super+Ctrl+T, theme sync), Lazygit and starship (the prompt), each with Omarchy's configuration, eza and zoxide (the `ls`, `lt` and `cd` aliases), and inxi (the hardware section of the debug report); swappy, the screenshot editor the screenshot notification opens (since 2026-10-14; Omarchy uses its own Tensaku); yt-dlp, for Chromium's Download Video extension; Fastfetch (About)<br><br>**The xtradeb PPA on Launchpad**, a community build of the Chromium project's source: Chromium, the default browser (`155.0.8059.39-1xtradeb1.2610.1`; since 2026-10-14; unlike Omarchy, Remove > Browser can take it off)<br><br>**The distro's own apt repository**, built from LocalSend's release (Ubuntu's archive has none): LocalSend, behind the Share menu; built from source (since 2026-10-16): ttfx, Omarchy's terminal text effects, which the screensaver runs; built from source (since 2026-12-05): Files (Folio), Omarchy's file manager, in place of Nautilus (docs/6, choice 134)<br><br>**This branch's `default/bash`, in the distro's config package:** the shell functions (compress and decompress, iso2sd, format-drive, the git worktree, rsync watcher, SSH port forwarding and SSH reconnection functions, and the tmux layout functions) |
| **Installable directly from the menu**<br>An entry of its own installs the app, with Omarchy's setup where branch `oaxaca` kept one; the entry is in parentheses | **Ubuntu's archive, main component:** Vim (Install > Editor)<br><br>**Ubuntu's archive, universe component:** Alacritty, Ghostty, Kitty, and Foot again after it was removed (Install > Terminal); Emacs, as emacs-pgtk (Install > Editor); RetroArch and its game launcher, Xbox Controllers (xpadneo) (Install > Gaming)<br><br>**Ubuntu's archive, multiverse component:** Dropbox, whose package downloads Dropbox's client on first run (Install > Service); Steam and Lutris, with NVIDIA's 32-bit libraries from the restricted component when an NVIDIA driver is installed (Install > Gaming)<br><br>**Mojang's own package**, downloaded from Mojang's site by the installer: Minecraft, with the distro's `oaxaca-gdk-pixbuf-compat` from its own apt repository (Install > Gaming; since 2026-10-16)<br><br>**Docker's own package**, downloaded from Docker's site by the installer, with Docker's apt repository for its `docker-ce-cli` dependency: Docker Desktop, with gnome-terminal from Ubuntu's universe component, which Docker asks for outside GNOME (Install > Development; since 2026-10-17)<br><br>**Vendors' apt repositories:** Chrome (Google's package, which adds Google's repository), Brave Origin (Brave's), Firefox (Mozilla's) (Install > Browser; Omarchy also offers Edge, Brave and Zen); VS Code (Microsoft's), Sublime Text (Sublime HQ's) (Install > Editor); 1Password, Spotify, Signal, Mullvad VPN, Tailscale, each from its vendor's (Install > Service); the GitHub CLI (GitHub's, Install > Development; since 2026-10-21)<br><br>**The xtradeb PPA on Launchpad:** Chromium again after it was removed (Install > Browser)<br><br>**The distro's own apt repository**, the package `oaxaca-superwhisper`, which downloads Superwhisper from its vendor when it is configured: Dictation (Superwhisper)<br><br>**The Snap Store:** Wave (Install > Terminal); the AWS CLI (`aws-cli`, published by Amazon Web Services, classic confinement; Install > Development; since 2026-10-21); Thunderbird, which Super+Shift+E opens while it is installed (Install > Service); NordVPN, published by NordVPN, and Bitwarden, published by 8bit Solutions LLC, Bitwarden's company, the app only (Install > Service; since 2026-10-16); LibreOffice, published by Canonical (Install > Productivity, a category branch `oaxaca` added; also in Ubuntu's archive, the `libreoffice` package in universe and its apps in main, and on Flathub, whose build drew its toolbar icons nearly invisible on the dark theme and its Save dialog larger than the screen on 2026-10-15); Obsidian, published by Obsidian (`obsidianmd`), classic confinement, which Super+Shift+O opens or offers to install, with Omarchy's theme sync (Install > Productivity; since 2026-10-22)<br><br>**Flathub:** VSCodium (Install > Editor); Xournal++, the Xournal++ team's Flatpak, and Kdenlive, KDE's (Install > Productivity; since 2026-10-17); OBS Studio, the OBS project's own Flatpak (Install > Productivity; OBS Studio's other official channel, its PPA, has no build for this Ubuntu release, and Ubuntu's archive has its own build in universe); NVIDIA GeForce NOW, through NVIDIA's installer, which adds Flathub itself, and Heroic, published by Heroic's developers (since 2026-10-16) (Install > Gaming)<br><br>**Vendors' install scripts:** Rust (rustup), OCaml (opam) (Install > Development); Ollama (Install > AI)<br><br>**Through mise, from each project's releases:** Ruby, Node.js, Bun, Deno, Go, Python, Zig, Java, .NET, Clojure, Scala, Elixir (Install > Development, through the preinstalled mise); the coding agents Claude Code, Codex, OpenCode, Antigravity CLI, Copilot CLI, Crush, Grok CLI, Pi, Oh My Pi (from GitHub), Hermes, Muse (through Meta's launcher script), Cursor CLI (Setup > Defaults > Agent); since 2026-10-16, Omarchy's Herdr, with Learn > Herdr once it is installed (Install > Development), and Cliamp (Install > Service)<br><br>**Language package registries**, after the language above: Rails from RubyGems, Phoenix from Hex, Laravel from Composer's registry (Install > Development)<br><br>**Nothing installed**, a launcher that opens the site in the browser: any web app, Omarchy's default set (ChatGPT, Grok, WhatsApp, Google Messages, Photos, Maps and Contacts, X, YouTube, Zoom, Discord) included, one at a time (Install > Web App); Xbox Cloud Gaming (Install > Gaming) |
| **Not included, available elsewhere**<br>No entry of its own; the general entry named installs the app as its source publishes it, without Omarchy's setup (checked 2026-10-14) | **Ubuntu's archive, main component** (Install > Package): Docker Engine, as docker.io, without Omarchy's Docker setup (Docker Desktop has its own entry, above)<br><br>**Ubuntu's archive, universe component** (Install > Package): Helix (hx), GitHub CLI (gh)<br><br>**The Snap Store** (Install > Snap): OpenClaw (published by a Snap Store developer, not by the OpenClaw project)<br><br>**Flathub** (Install > Flatpak): LM Studio, the Sunshine streaming host, Moonlight, Pinta |
| **Not included**<br>No entry of its own, and not in Ubuntu's archive, the Snap Store or Flathub (checked 2026-10-14) | Omarchy's own apps (the `omacom-io` projects), shipped with Omarchy: Omawrite, Omacalc (GNOME Calculator takes its place, above), Omacut, and Tensaku, Omarchy's screenshot editor (swappy takes its place, above). Herdr is installable from the menu, above.<br><br>Other apps Omarchy shipped: Aether, Lazydocker. Cliamp is installable from the menu, above. Also try, Omarchy's `tobi-try` package, which Omarchy's shell sets up when it is present; left out by the distro's maintainer (the distro's docs/6, choice 80).<br><br>Shipped with Omarchy, removed with their setup: Omarchy's LazyVim configuration for Neovim; the Docker database installer and the Windows VM, which run on Docker, whose setup branch `oaxaca` removed.<br><br>Menu installers dropped because they install Arch or AUR packages: the AI desktop apps ChatGPT (Omarchy installed OpenAI's Codex desktop app), Grok Bot, Hermes Desktop (the Snap Store has only the Hermes agent's command-line tool) and Perplexity (the Snap Store's Perplexity desktop app is a third party's, not matched to Omarchy's package); ONCE; Battle.net (Omarchy ran Blizzard's installer through umu-launcher).<br><br>Arch's package sources: the AUR and Arch packages (Install > AUR), replaced by Install > Package (Ubuntu's archive), Install > Snap (the Snap Store) and Install > Flatpak (Flathub). |

## Removals

`PORT-REMOVALS.md`, next to this file, lists everything branch `oaxaca` removed from Omarchy (files, menu entries, packages, features cut inside kept files, and tests), the reason recorded for each, whether that reason holds, and a ranked restore list (audit of 2026-10-16).

## Tests

`./test/all` runs Omarchy's command-line and shell tests (`test/cli`, `test/shell.d/*-test.sh`); `AGENTS.md` describes them. On 2026-10-16 the 62 shell test files that failed on this branch were sorted: a test of something branch `oaxaca` deleted was deleted, a test of Arch behavior in a script branch `oaxaca` kept was rewritten for the Ubuntu behavior of branch `oaxaca` (apt, dpkg, Ubuntu's `sudo` group and unit names), and the failures that were real bugs were fixed in the scripts (`omarchy-launch-desktop` and the application library dropped the `.desktop` suffix that ids such as Telegram's `org.telegram.desktop` need).

The deleted test files and test cases are listed in `PORT-REMOVALS.md`, "Tests".

What the tests need on the machine that runs them, beyond the build tools: `lua` (Ubuntu's `lua5.5`) for the Hyprland configuration tests, `rg` (`ripgrep`) for the plugin, power-profile and Codex usage tests, `node` (Ubuntu's `nodejs`) for the 47 test files that run JavaScript through `run_node_test` or `require_command node`, a UTF-8 locale that loads (a shell exporting `LOCPATH` breaks the locale test), and a checkout whose directories are not group-writable (a checkout made under umask 0002 fails the Plymouth publisher's ownership check, which guards the installed, root-owned tree).

## Merging a new Omarchy tag

The merge happens on a temporary branch, `merge-<new tag>`, so that `oaxaca` stays releasable:
`santisbon/oaxaca`'s `make release` releases only from `oaxaca`.

```
git fetch upstream --tags
git switch -c merge-<new tag> oaxaca
git merge <new tag>
DISTRO_ID=x DISTRO_NAME=X port/rename.sh --tree <a copy>   # proves the rename still applies
```

To test the merge branch, set four values in `santisbon/oaxaca`'s `distro.conf` without committing
the change: `OMARCHY_TAG` to the new tag, and `OMARCHY_PORT_DATE`, `OMARCHY_PORT_COUNT` and
`OMARCHY_PORT_COMMIT` to the merge branch's last commit (its date in UTC as `YYYYMMDD`,
`git rev-list --count <new tag>..HEAD`, `git rev-parse --short=8 HEAD`). With this checkout
committed, `scripts/build.sh` stops the build when those three do not name its HEAD. Then rebuild
`packages/desktop` from this checkout (`UPSTREAM_DIR=<this checkout> make build PKG=packages/desktop`)
and run, in `santisbon/oaxaca`, `make rootfs PROFILE=desktop`, `make rootfs` and `make rootfs-test`
(the boot test), `make upgrade-test` (the published packages upgraded to the new build in a
chroot) and `make session-upgrade-test` (the published desktop updated inside its running session,
which is where the migrations run). Afterwards put the four values back and run `make render`, so
that `santisbon/oaxaca` matches its last commit again. What the merge does not take goes into a
section of its own at the end of `PORT-REMOVALS.md`, with the reason for each.

A fix released during the merge is a commit on `oaxaca`. Before that release, put the four values
back to what `oaxaca` follows, because `make release` commits every change in
`santisbon/oaxaca`. After that release, run `git merge oaxaca` on the merge branch, so that the
fast-forward below stays possible.

When the tests pass:

```
git switch oaxaca
git merge --ff-only merge-<new tag>
git push origin oaxaca <new tag>
git branch -d merge-<new tag>
```

`git merge --ff-only` moves `oaxaca` to the merge branch's last commit and refuses if `oaxaca` has
a commit the merge branch lacks. `git push` sends the tag to `santisbon/omarchy` as well
as `oaxaca`: the build repository's `build.sh` fetches `refs/tags/<OMARCHY_TAG>` from `santisbon/omarchy` to
count `oaxaca`'s commits since the tag. The next `make release` commits the new `OMARCHY_TAG`.

- Migrations: `migrations/` holds branch `oaxaca`'s own and those Omarchy's tags added after v4.0.4
  (its README says why Omarchy's 106 up to v4.0.4 were deleted). Every migration the new tag adds
  is read before it can run on an installed system: one that calls pacman, limine, snapper or
  another Arch tool, or names Arch's packages, is ported or deleted during the merge; one that
  only edits the user's files is kept as it comes. A change on this branch that
  moves a user's files gets a migration of its own through `omarchy-dev-add-migration`.

- The icon font: `default/fonts/omarchy/omarchy.ttf` holds the distro's mark at `U+E900`, where
  Omarchy's has Omarchy's mark (the distro's docs/6, choice 104). git cannot merge two versions
  of a binary font, so when a tag changes the font, take the tag's version and draw the mark
  into it again, from the build repository's `make branding` output: in this checkout,
  `git checkout --theirs default/fonts/omarchy/omarchy.ttf`, then
  `OMARCHY_PATH=$PWD bin/omarchy-dev-font replace U+E900 <build repository>/build/branding/mark.svg --name distro --label "<the line the README had>"`.
  The command keeps the tag's other glyphs and rewrites the README's `U+E900` line.

- Ubuntu components keep Ubuntu's configuration (stonking's packages, not another release's) unless a reason specific to this desktop, or to hardware it runs on, is written down; see the distro repository's `docs/6 - omarchy-port.md`, section "Ubuntu's configuration, not Omarchy's".
- Oaxaca supports other hardware, not only the Legion (since 2026-10-16; docs/6, choice 48): Omarchy's fixes for other machines in `install/hardware/` are kept or restored, each gated on Omarchy's own device check and written for Ubuntu (`/etc/modprobe.d` options instead of Limine kernel parameters, Ubuntu package names), within the distro's policy (a DKMS driver only with every step presented to the user, Ubuntu's kernel and GRUB). A fix that cannot meet it is listed in `PORT-REMOVALS.md` with the reason.
