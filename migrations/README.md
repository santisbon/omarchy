# Migrations

A migration is a script in this directory, named by a Unix timestamp (`omarchy-dev-add-migration`
takes the latest commit's date), that `omarchy-migrate` runs once per user, as that user, and then
marks done with a file of the same name under `~/.local/state/omarchy/migrations/`. The runner is
`bin/omarchy-migrate`; `omarchy-update` runs the runner after the package upgrade, and
`omarchy-migrate-notify.service` offers the pending migrations at login. A fresh user starts with
every shipped migration marked done (`omarchy-provision-user`, first install), so a migration only
ever runs for users who existed before the change the migration repairs.

This directory holds branch `oaxaca`'s own migrations and the migrations Omarchy's tags added after
v4.0.4. Omarchy's migrations up to v4.0.4 (106 files, `1778623107.sh` to `1789444024.sh`) were
deleted on branch `oaxaca` on 2026-10-11: those scripts repair Arch installs made before that tag,
call pacman, limine and snapper, and no system built from this branch ever ran the state those
scripts move away from. On every merge of a new Omarchy tag, each migration the new tag adds is
read before it can run on an installed system: one that calls pacman, limine, snapper or another
Arch tool, or names Arch's packages, is ported (apt in place of pacman, Ubuntu's names) or
deleted; one that only edits the user's files is kept as it comes. On 2026-12-16, 138 of the 166
migrations here came from Omarchy's tags: 47 ported, 91 unchanged. See `PORT.md`, "Merging a new
Omarchy tag".

Most migrations edit only the user's files. A migration that changes the system (installs or
removes a package, writes under /etc, rebuilds the initramfs) runs those commands through sudo;
on 2026-12-16, 32 of the 166 did. When `omarchy-update` runs the migrations, `omarchy-migrate`
asks for the sudo password again before the first pending migration if sudo's authorization was
lost during the package upgrade. Every migration must be safe to run for a user who never had
the old state (exit 0 when there is nothing to do).
