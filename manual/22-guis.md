# GUIs

## Files

Files (Folio) is the graphical file manager. `Super + Shift + F` opens it, and `Super + Shift + Alt + F` opens it in the directory your terminal is sitting in, which saves a lot of clicking. `Ctrl + L` lets you type a path, and hitting `Space` on any file previews it at full size without opening it.

Plug in a USB stick or an SD card and it's mounted automatically, so it just shows up in the sidebar. For anything more involved — formatting a drive, checking SMART health, creating partitions — launch _Disks_ from the app launcher (`Super + Space`).

An encrypted drive asks for its password when it's plugged in. To have one unlock on its own, add a keyfile to it with `sudo cryptsetup luksAddKey /dev/sdX1 <keyfile>` and put that keyfile at `~/.config/omarchy/drive-keys/<UUID>`, named by the UUID that `lsblk -dno UUID /dev/sdX1` prints for the encrypted partition, and readable only by you (`chmod 600`). If that keyfile is missing or refused, you're asked for the password as usual.

Double-clicking follows sensible defaults: pictures, videos, and music open in Omaview, PDFs in Document Viewer, Markdown in Omawrite, and plain text in your editor, Plain unless you pick another under _Setup > Defaults > Editor_.

> **Oaxaca: works differently.** PDFs open in Papers, GNOME's successor to Document Viewer (Evince) and Ubuntu's own default viewer, because Ubuntu 26.10 carries Evince only as an alpha.

> **Oaxaca: works differently.** Pictures open in imv and videos in mpv, because Oaxaca keeps imv and mpv in place of Omaview. Markdown and plain text open in your editor, nano unless you pick another under _Setup > Defaults > Editor_, because Omawrite and Plain are not in Oaxaca.

## Disktree

When the drive fills up and you have no idea what's eating it, launch [Disktree](https://github.com/tobi/disktree) from the app launcher (`Super + Space`). It shows a graphical treemap of your home directory. Larger blocks take up more space; walk into directories with the keyboard or mouse, mark what should go, and review your selections before removing anything. Run `disktree --disk` to scan the whole disk.

## Obsidian

[Obsidian](https://obsidian.md/) is a free and highly extensible note taking application that uses simple Markdown files for storage.

Obsidian is free for all purposes, including personal, commercial, and non-profit use.

Obsidian also offers a [commercial add-on for syncing](https://obsidian.md/sync) with mobile apps on iOS and Android. (https://obsidian.md/pricing).

You start Obsidian with `Super + Shift + O`. To use theme syncing, you must select the `Omarchy` theme under settings.

> **Oaxaca: works differently.** Obsidian is not preinstalled. _Install > Productivity > Obsidian_ installs Obsidian's own snap from the Snap Store, and _Remove > Productivity > Obsidian_ removes it, leaving your vaults. Before the snap is installed, `Super + Shift + O` opens that installer.

## Omawrite

[Omawrite](https://github.com/omacom-io/omawrite) is Omarchy's own dead-simple Markdown writing app. No vaults, no plugins, just you and the words.

You start Omawrite with `Super + Shift + W`.

> **Oaxaca: removed.** Omawrite and its `Super + Shift + W` binding are not in Oaxaca: Omawrite has no build in Ubuntu's archive, on Flathub or on the Snap Store.

## Pinta

[Pinta](https://www.pinta-project.com/) is a basic image editing tool that's great for cropping, resizing, and other basic manipulations. Just don't expect a Photoshop alternative. But it's still got a Magic Wand and layers!

You start Pinta via the application launcher (`Super + Space`).

> **Oaxaca: removed.** Pinta is not preinstalled. Pinta can be installed from Flathub with _Install > Flatpak_.

## Aether

[Aether](https://github.com/bjarneo/aether) is a theming application that can extract colors from a background image and turn them into a complete, cohesive theme. It's the easiest way to [make your own theme](43-making-your-own-theme.md).

You start Aether via the application launcher (`Super + Space`).

> **Oaxaca: removed.** Aether is not in Oaxaca: Aether is not in Ubuntu 26.10's archive, and Aether's repository has no licence, so the distro cannot redistribute Aether.

## LocalSend

[LocalSend](https://localsend.org/) lets you send files to other devices on the same network running the app, like Apple's AirDrop. It's cross-platform, though, so you can send files to and from Windows, macOS, Android, iOS, and of course Linux.

> **Oaxaca: works differently.** Ubuntu's archive has no LocalSend, so Oaxaca preinstalls LocalSend from the distro's own apt repository, repackaged from LocalSend's own release builds.

You can open the Share menu on `Super + Ctrl + S` or under _Trigger > Share_ in the Omarchy menu. It gives you four options:

- **Clipboard** sends whatever you've copied as a text file. Great for getting a link or a snippet onto your phone without emailing yourself.
- **File** opens a file picker where you can select several at once.
- **Folder** sends an entire directory.
- **Receive** opens LocalSend proper so another device can send something to you.

The same thing works from the terminal with `omarchy share clipboard`, `omarchy share file [path]`, and `omarchy share folder [path]`. Leave the path off and you get the picker.

You can also send straight from the file manager: right-click any selection in Files and share it with LocalSend.

Omarchy's firewall is closed by default except for LocalSend's port, so this works out of the box on a fresh install. See [security](48-security.md).

## LibreOffice

[LibreOffice](https://www.libreoffice.org/) is a complete office package with word processor, spreadsheet, presentations, drawing application, and more. It's compatible with files from Microsoft Office, so this is a great way to be able to open those Word documents.

You start LibreOffice via the application launcher (`Super + Space`).

> **Oaxaca: works differently.** LibreOffice is not preinstalled. _Install > Productivity > LibreOffice_ in the menu installs Canonical's LibreOffice snap from the Snap Store, and _Remove > Productivity > LibreOffice_ removes LibreOffice again.

## Game Vibes

Game Vibes, in the application launcher (`Super + Space`), is where Omarchy's little games live: Checkmate, a 3D chess game against a friend or the built-in opponent; Cards, Klondike solitaire; Death Wish, a pixel-precise platformer of ten rooms full of spikes and saws; and Neon Swarm, an arcade shooter. Each is a single web page that follows your theme. Pick one with the arrows and `Enter`, and come back to the list with `Esc` from a game's title screen or `Q` while it's paused. It opens full screen: `Super + F` makes it a window, and `Super + W` closes it. Press `N` in the list to start a new game with your agent, or `V` on a game to open it with the agent chat beside it and keep working on it live.

The games you make with an agent show up here too: choose _Make something cool → Game_ in the agents panel and describe one, or name a game already in Game Vibes to keep working on it. The agent copies it into `~/Games/vibes`, where it's yours to change, and opens it when it's done. You can make that copy yourself with `omarchy games vibes copy <game>`. A game someone else shares installs like a theme: choose _Install > Gaming > Game Vibes_ and paste its git address, or run `omarchy games vibes install <git-repo-url>`. _Remove > Gaming_ takes one out again, and _Update > Game Vibes Games_ fetches new versions. Games use the copy of three.js that comes with Omarchy, so they play without a connection.

## Omacalc

[Omacalc](https://github.com/omacom-io/omacalc) is Omarchy's own dead-simple calculator, which opens in a floating window.

You start Omacalc with `Super + Shift + Q` (or the calculator key, if your keyboard has one).

> **Oaxaca: works differently.** Omacalc is not in Oaxaca, because Omacalc has no Ubuntu build. GNOME Calculator is preinstalled in Omacalc's place, takes Omacalc's bindings (`Super + Shift + Q` and the calculator key) and opens in a floating window as Omacalc does.

## Signal

[Signal](https://signal.org/) is the pioneer of E2E encrypted messaging, and a great communication option for anyone who'd prefer not to go through one of the big tech conglomerates.

You start Signal with `Super + Shift + G`. It's not part of the base install, so the first time you hit that, Omarchy will offer to install it for you (it's also under _Install > Service_ in the Omarchy menu).

> **Oaxaca: works differently.** Signal's installer adds Signal's own apt repository and installs the `signal-desktop` package from there, so Signal's updates arrive with the system's.

## mpv

[mpv](https://mpv.io/) is a simple, fast media player that'll play almost anything from any source. Great for watching videos.

You start mpv via the application launcher (`Super + Space`) or just double-click on a video in the file manager.

## OBS Studio

[OBS Studio](https://obsproject.com/) lets you record or stream video from multiple inputs. You can mix a screencast with a webcam with a microphone input. It's what was used to record the Omarchy screencasts.

It's not part of the base install: install it from _Install > Productivity > OBS Studio_ in the Omarchy menu (`Super + Space`), which installs the OBS project's own Flatpak from Flathub. Then start it via the application launcher (`Super + Space`). _Remove > Productivity > OBS Studio_ removes OBS Studio again.

> **Oaxaca: works differently.** Oaxaca offers the Flathub build because the OBS project's other official channel, its PPA, has no build for Ubuntu 26.10.

## Kdenlive

[Kdenlive](https://kdenlive.org/) is an excellent video editor. Perfect for working on video that comes out of OBS Studio before sharing it.

It's not part of the base install: install it from _Install > Productivity > Kdenlive_ in the Omarchy menu (`Super + Space`), which installs KDE's Flatpak from Flathub. Then start it via the application launcher (`Super + Space`). _Remove > Productivity > Kdenlive_ removes Kdenlive again.
