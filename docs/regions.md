# Regional defaults

A region profile is a folder of install defaults for one market: which shipped web apps a new install gets, their hotkeys, and the theme a new user starts with. On Oaxaca there is one profile, `global`, in `default/regions/global/`. Omarchy's China profile, with its mirrors, launchers and edition switch, is left out (`PORT-REMOVALS.md`).

`omarchy-region` prints the machine's region: the contents of `/etc/omarchy/region`, or `global` when that file is missing, as it is on every Oaxaca install. `omarchy-region-global` succeeds on a machine whose region is `global`, so a menu entry that should show only there tests it rather than reading the file.

## The profile's files

- `applications`: the launchers in `applications/` the region installs, by file name without `.desktop`, one per line, with blank lines and `#` comments allowed. `omarchy-refresh-applications` copies exactly these. `/etc/skel` seeds every shipped launcher before the region is known, so a user's first install (`omarchy-provision-user --first-install`) removes them all before that copy; later refreshes never remove a launcher, so a user who adds one back keeps it.
- Hotkeys: the preinstalled web app hotkeys live in `default/hypr/bindings/regions/global.lua`. `default/hypr/bindings/applications.lua` loads the region's file (`o.region()`, which asks `omarchy-region`) on every config reload; a region with no file binds no web app hotkeys.
- `theme`: the name of the theme a new user starts with (Tokyo Night) (`install/user/theme.sh`). It is seeded only when the user has no theme yet. A theme made for the computer comes first: `omarchy-theme-default` prints the built-in theme whose `hardware` file matches the machine, and the region's theme otherwise ([`docs/theming.md`](theming.md)).
- `timezones`: the timezones Omarchy's installer maps to this profile. Nothing on Oaxaca reads it; it stays so the profile keeps the format Omarchy's tools expect.

A region is not a language: Setup > Region > Language and Formats set the locale, independently of the profile.
