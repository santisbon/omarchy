# Welcome to Oaxaca!

> **Oaxaca: about this manual.** The desktop and manual are based on Omarchy's. Where Oaxaca works differently, a note like this one says how.

Omarchy is an [omakase](https://manuals.omamix.org/3/omacom/76/omakase-computing) Linux distribution based on [Arch](https://archlinux.org/), the tiling window manager [Hyprland](https://hypr.land/), and the desktop construction-kit [Quickshell](https://quickshell.org/). It ships with everything a modern, savvy computer user needs to be productive immediately. From [Neovim](https://neovim.io/) (btw) to Google Chrome, [Obsidian](https://obsidian.md/) to LibreOffice, and [Hype](https://github.com/omacom/hype) to [Monologue](https://github.com/omacom/monologue). Hell, even a retro Winamp-style music player is there!

> **Oaxaca: works differently.** Oaxaca is built on Ubuntu 26.10 ("stonking") with apt for packages, instead of Arch Linux with pacman, and keeps Hyprland, Quickshell and Omarchy's shell, themes and fonts on top. Of the applications named above, Neovim is preinstalled (without Omarchy's LazyVim configuration), Chromium is preinstalled in place of Google Chrome, which _Install > Browser > Chrome_ installs from Google's apt repository, LibreOffice (Canonical's snap) is installed on demand from _Install > Productivity_, and the Winamp-style player, cliamp, from _Install > Service_. Hype and Monologue, Omarchy's own apps, are not part of Oaxaca.

> **Oaxaca: works differently.** Obsidian is not preinstalled: Install > Productivity > Obsidian installs Obsidian's own snap from the Snap Store.

> **Oaxaca: works differently.** On Oaxaca the commands are named `oaxaca-*` (with `oaxaca` as the command dispatcher), the user's folders are `~/.config/oaxaca`, `~/.local/state/oaxaca` and `~/.local/share/oaxaca`, and the menu calls itself the Oaxaca menu. Links under Omarchy's names (`omarchy-*`, `omarchy`, `~/.config/omarchy` and the other two folders) point to Oaxaca's, so the `omarchy` commands and paths this manual uses still work.

This isn't just a grab bag of preinstalled packages, though. It's a complete system designed with both aesthetics and productivity in mind. Because a _beautiful_ system is a _motivating_ system, and productivity has always been [downstream from motivation](https://world.hey.com/dhh/beautiful-motivations-6fef7c73). There's zero bloat here: Just everything I use.

It's true that developing an eye for the beauty of a TUI-heavy, theme-delighted, tiling-window-managed system like Omarchy can be an acquired taste. But that's why you're here, isn't it? To experience something a little outside of your comfort zone? To embark on a little bit of an adventure into a new way of working with computers? I hope so.

Omarchy isn't like Windows and it's not like macOS either. It's not trying to be as familiar as possible. It's trying to be beautiful and _better_. Embrace the Linux-ness of it all. Manually editing some config files, sure. Heavy on the terminal, definitely.

Let's get started with the basics.
