#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"
source "$SHELL_TEST_DIR/fixtures/sudo-boundary-test.sh"
copy_boundary_file bin/omarchy-update
test_tmp="$boundary_tmp"
sed -i "s#/tmp/omarchy-update\.log#$test_tmp/update.log#" "$SUDO_TEST_ROOT/bin/omarchy-update"
stub_bin="$SUDO_TEST_ROOT/bin"

# Every step omarchy-update runs, recorded in order with the unattended flag it
# was handed. One of them can be told to fail. omarchy-update-available is here
# so a recheck after the update would show up as an unexpected step.
steps=(
  omarchy-update-lock
  omarchy-update-requires-free-space
  omarchy-update-confirm
  omarchy-snapshot
  omarchy-update-stay-awake
  omarchy-update-dev
  omarchy-update-system-pkgs
  omarchy-migrate
  omarchy-restart-shell
  omarchy-hook
  omarchy-restart-browser
  omarchy-update-mise
  omarchy-update-flatpak
  omarchy-update-orphan-pkgs
  omarchy-update-pkg-prune
  omarchy-update-analyze-logs
  omarchy-done
  omarchy-shell
  omarchy-update-available
  omarchy-update-restart
)

for step in "${steps[@]}"; do
  rm -f "$stub_bin/$step"
  cat >"$stub_bin/$step" <<'STUB'
#!/bin/bash
step=${0##*/}
# The pending check is a step of its own, so the order around the restart shows.
if [[ $step == "omarchy-migrate" && ${1:-} == "--pending" ]]; then
  step+=":--pending"
fi
printf '%s unattended=%s\n' "$step" "${OMARCHY_UPDATE_UNATTENDED:-}" >>"$STEP_LOG"
[[ $step != "omarchy-migrate:--pending" || ${NO_PENDING:-} != 1 ]] || exit 1
if [[ ${0##*/} == "omarchy-update-orphan-pkgs" ]]; then
  printf '%s\n' "$@" >"$STEP_LOG.orphan-args"
fi
if [[ ${0##*/} == "omarchy-shell" ]]; then
  printf '%s\n' "$*" >"$STEP_LOG.shell-args"
fi
if [[ ${0##*/} == "omarchy-update-analyze-logs" ]]; then
  printf '%s\n' "$*" >"$STEP_LOG.analyze-args"
fi
[[ ${FAILING_STEP:-} != "${0##*/}" ]] || exit "${FAILING_STATUS:-1}"
STUB
  chmod +x "$stub_bin/$step"
done

# OMARCHY_UPDATE_LOGGED stands in for the script(1) wrapper the update re-execs
# itself under; the stubbed lock reports itself already held.
run_update() {
  : >"$test_tmp/steps"
  STEP_LOG="$test_tmp/steps" \
    FAILING_STEP="${FAILING_STEP:-}" \
    FAILING_STATUS="${FAILING_STATUS:-1}" \
    OMARCHY_UPDATE_LOGGED=1 \
    PATH="$stub_bin:$PATH" \
    "$SUDO_TEST_ROOT/bin/omarchy-update" "$@" >"$test_tmp/out" 2>"$test_tmp/err"
}

steps_run() {
  cut -d' ' -f1 "$test_tmp/steps"
}

# Every step of a whole update, in order. $1 asks for the one a person confirms;
# an empty $2 leaves out the shell restart, for an update with nothing to migrate.
# Stay Awake bookends the work, so it is here twice. Oaxaca has no keyring or
# AUR step (apt has neither), and prunes the package cache after the upgrade
# rather than before the snapshot (bin/omarchy-update says why).
expected_steps() {
  printf '%s\n' \
    omarchy-update-lock \
    omarchy-update-requires-free-space \
    ${1:+omarchy-update-confirm} \
    omarchy-snapshot \
    omarchy-update-stay-awake \
    omarchy-update-dev \
    omarchy-update-system-pkgs \
    omarchy-migrate:--pending \
    ${2-omarchy-restart-shell} \
    omarchy-migrate \
    omarchy-update-orphan-pkgs \
    omarchy-update-analyze-logs \
    omarchy-done \
    omarchy-shell \
    omarchy-update-restart \
    omarchy-hook \
    omarchy-update-mise \
    omarchy-update-flatpak \
    omarchy-update-pkg-prune \
    omarchy-restart-browser \
    omarchy-update-stay-awake \
    omarchy-update-restart
}

run_update -y || fail "an update where everything works reports a failure"
diff <(expected_steps) <(steps_run) >"$test_tmp/order" ||
  fail "an update where everything works does not run every step in order" "$(cat "$test_tmp/order")"
pass "an update where every step works runs all of them, in order"
[[ $(cat "$test_tmp/steps.orphan-args") == "-y" ]] || fail "an unattended update approves orphan removal"
pass "an unattended update approves orphan removal"
[[ $(cat "$test_tmp/steps.shell-args") == "-q omarchy.system-update clear" ]] ||
  fail "a finished update clears the shell update indicator" "$(cat "$test_tmp/steps.shell-args")"
pass "a finished update clears the shell update indicator without rechecking"

# Whatever is already in the log when the update starts is not this update's;
# the log check reads only what came after it.
printf 'earlier output\n' >"$test_tmp/update.log"
run_update -y || fail "an update after earlier logged output reports a failure"
[[ $(cat "$test_tmp/steps.analyze-args") == "$(stat -c %s "$test_tmp/update.log")" ]] ||
  fail "the log check starts where the update's own output does" "$(cat "$test_tmp/steps.analyze-args")"
rm "$test_tmp/update.log"
run_update -y || fail "an update without a log reports a failure"
[[ $(cat "$test_tmp/steps.analyze-args") == "0" ]] || fail "without a log the check reads from the start"
pass "the update hands the log check the offset its own output starts at"

analyzer_bin="$test_tmp/analyzer-bin"
mkdir -p "$analyzer_bin"
sed "s#/tmp/omarchy-update\.log#$test_tmp/analyze.log#" "$ROOT/bin/omarchy-update-analyze-logs" >"$analyzer_bin/omarchy-update-analyze-logs"
grep -qF "$test_tmp/analyze.log" "$analyzer_bin/omarchy-update-analyze-logs" && ! grep -qF /tmp/omarchy-update.log "$analyzer_bin/omarchy-update-analyze-logs" ||
  fail "the log check under test reads the test's log"
chmod +x "$analyzer_bin/"*
analyze() { PATH="$analyzer_bin:$PATH" omarchy-update-analyze-logs "$@"; }
build="update-initramfs: Generating /boot/initrd.img-7.3.0-11-generic"
failed="update-initramfs: failed for /boot/initrd.img-7.3.0-11-generic with 1."
printf '%s\n' "$build" >"$test_tmp/analyze.log"
earlier_end=$(stat -c %s "$test_tmp/analyze.log")
printf '%s\n' "$build" "$failed" >>"$test_tmp/analyze.log"
[[ $(analyze "$earlier_end") == *"may have failed"* ]] || fail "an earlier successful build hides the update's failed one"
printf '%s\n' "$build" "$failed" >"$test_tmp/analyze.log"
for start in "" 999999 "a[0]"; do
  [[ $(analyze "$start") == *"may have failed"* ]] || fail "an unusable offset (${start:-none}) does not read the whole log"
done
pass "the log check reads only the update's own output, or all of it without a usable offset"

grep -q '^omarchy-update-system-pkgs unattended=1$' "$test_tmp/steps" ||
  fail "-y does not mark the update unattended"
run_update </dev/null || fail "a confirmed update reports a failure"
diff <(expected_steps confirmed) <(steps_run) >"$test_tmp/order" ||
  fail "a confirmed update runs a different set of steps" "$(cat "$test_tmp/order")"
grep -q '^omarchy-update-system-pkgs unattended=$' "$test_tmp/steps" ||
  fail "an update a person confirmed is treated as unattended"
pass "-y is what marks an update unattended, not the update itself"
[[ $(cat "$test_tmp/steps.orphan-args") == "-y" ]] || fail "a confirmed update approves orphan removal"
pass "a confirmed update approves orphan removal"

NO_PENDING=1 run_update -y || fail "an update with nothing to migrate reports a failure"
diff <(expected_steps "" "") <(steps_run) >"$test_tmp/order" ||
  fail "an update with nothing to migrate restarts the shell anyway" "$(cat "$test_tmp/order")"
pass "an update restarts the shell before migrating only when migrations are pending"

# Migrations ship with the packages the upgrade installs and are written against
# them. Running them against what is still on disk is the failure this ordering
# exists to prevent, so the update stops where the packages did.
if FAILING_STEP=omarchy-update-system-pkgs run_update -y; then
  fail "an update whose packages did not upgrade passes for a whole one"
fi
for step in omarchy-migrate omarchy-restart-shell omarchy-hook omarchy-update-mise omarchy-update-flatpak omarchy-update-restart; do
  if grep -q "^$step " "$test_tmp/steps"; then
    fail "a blocked package upgrade still runs $step"
  fi
done
pass "a blocked package upgrade stops the update before it migrates"

# omarchy-snapshot exits 127 where snapshots are deliberately absent (no btrfs
# root or no Timeshift); that is not worth a word. Any other failure is not
# worth blocking the update over, but must not pass for a snapshot either.
FAILING_STEP=omarchy-snapshot FAILING_STATUS=127 run_update -y ||
  fail "an update without snapshot support reports a failure"
diff <(expected_steps) <(steps_run) >"$test_tmp/order" ||
  fail "an update without snapshot support skips steps" "$(cat "$test_tmp/order")"
! grep -q 'without a snapshot' "$test_tmp/err" ||
  fail "an update without snapshot support warns about the missing snapshot"
pass "an update without snapshot support continues quietly"

FAILING_STEP=omarchy-snapshot FAILING_STATUS=1 run_update -y ||
  fail "a failed snapshot fails the update"
diff <(expected_steps) <(steps_run) >"$test_tmp/order" ||
  fail "a failed snapshot skips update steps" "$(cat "$test_tmp/order")"
grep -q 'Continuing the update without a snapshot' "$test_tmp/err" ||
  fail "a failed snapshot passes silently" "$(cat "$test_tmp/err")"
pass "a failed snapshot warns and the update continues"

# Optional tools may fail after system packages have already changed. Verify
# boot files and release Stay Awake before offering a reboot.
FAILING_STEP=omarchy-update-mise run_update -y || fail "a failed mise update prevents system update completion"
diff <(expected_steps) <(steps_run) >"$test_tmp/order" ||
  fail "a failed mise update skips later update steps" "$(cat "$test_tmp/order")"
grep -q "omarchy update mise" "$test_tmp/err" || fail "the tool update failure has no retry guidance"
pass "a mise failure still finishes the update, offers a reboot and explains how to retry"

FAILING_STEP=omarchy-update-flatpak run_update -y || fail "a failed Flatpak update prevents system update completion"
diff <(expected_steps) <(steps_run) >"$test_tmp/order" ||
  fail "a failed Flatpak update skips later update steps" "$(cat "$test_tmp/order")"
grep -q "omarchy update flatpak" "$test_tmp/err" || fail "the Flatpak update failure has no retry guidance"
pass "a Flatpak failure still finishes the update, offers a reboot and explains how to retry"

# Multiple Hyprland PIDs must not break the deleted-executable reboot check.
restart_bin="$test_tmp/restart-bin"
restart_home="$test_tmp/restart-home"
mkdir -p "$restart_bin" "$restart_home" "$test_tmp/modules/6.14.0-test"
: >"$test_tmp/modules/6.14.0-test/modules.builtin"

cat >"$restart_bin/uname" <<'SH'
#!/bin/bash
printf '6.14.0-test\n'
SH
cat >"$restart_bin/pacman" <<'SH'
#!/bin/bash
exit 0
SH
cat >"$restart_bin/pgrep" <<'SH'
#!/bin/bash
printf '101\n202\n'
SH
cat >"$restart_bin/readlink" <<'SH'
#!/bin/bash
case "$*" in
  /proc/101/exe) printf '/usr/bin/Hyprland\n' ;;
  /proc/202/exe) printf '/usr/bin/Hyprland (deleted)\n' ;;
  *) exit 1 ;;
esac
SH
cat >"$restart_bin/omarchy-i18n" <<'SH'
#!/bin/bash
printf '%s\n' "$1"
SH
cat >"$restart_bin/gum" <<'SH'
#!/bin/bash
printf '%s\n' "$*" >>"$RESTART_PROMPTS"
exit 1
SH
chmod +x "$restart_bin"/*

: >"$test_tmp/restart-prompts"
HOME="$restart_home" \
  OMARCHY_KERNEL_MODULES_PATH="$test_tmp/modules" \
  RESTART_PROMPTS="$test_tmp/restart-prompts" \
  PATH="$restart_bin:$ROOT/bin:$PATH" \
  "$ROOT/bin/omarchy-update-restart" --reboot-only >/dev/null
grep -q "update.hyprlandReboot" "$test_tmp/restart-prompts" ||
  fail "omarchy-update-restart offers a reboot when a later Hyprland PID runs a deleted binary" "$(cat "$test_tmp/restart-prompts")"
pass "omarchy-update-restart checks every Hyprland PID for a deleted executable"


# Lost sudo authorization (for example after an NTP clock step invalidates
# sudo's timestamp mid-update): the next privileged step re-authenticates after
# a warning and a desktop notification, and stops the update when that fails.
# The upgrade drops the cached credential; the notification commands log here.
for notify in omarchy-notification-send omarchy-notification-dismiss; do
  cat >"$stub_bin/$notify" <<'STUB'
#!/bin/bash
printf '%s %s\n' "${0##*/}" "$*" >>"$STEP_LOG"
STUB
  chmod +x "$stub_bin/$notify"
done
cat >"$stub_bin/omarchy-update-system-pkgs" <<'STUB'
#!/bin/bash
printf 'omarchy-update-system-pkgs unattended=%s\n' "${OMARCHY_UPDATE_UNATTENDED:-}" >>"$STEP_LOG"
/usr/bin/rm -f "$SUDO_TEST_CACHE"
[[ ${REAUTH_FAILS:-0} != 1 ]] || : >"$SUDO_TEST_CACHE.refuse"
STUB
rm "$stub_bin/sudo"
cat >"$stub_bin/sudo" <<'STUB'
#!/bin/bash
if [[ -e $SUDO_TEST_CACHE.refuse && $* == "true" ]]; then
  exit 1
fi
exec "$SUDO_TEST_ROOT/mock/sudo" "$@"
STUB
chmod +x "$stub_bin/omarchy-update-system-pkgs" "$stub_bin/sudo"

reset_boundary
run_update -y || fail "an update that lost sudo and re-authenticated succeeds" "$(cat "$test_tmp/err")"
grep -q "Sudo authorization expired" "$test_tmp/err" || fail "a lost authorization is reported in the terminal" "$(cat "$test_tmp/err")"
python3 - "$test_tmp/steps" <<'PY' || fail "a lost authorization notifies, re-authenticates and dismisses before migrations" "$(cat "$test_tmp/steps")"
import sys
s = [l.split(' unattended=')[0] for l in open(sys.argv[1]).read().splitlines()]
pkgs, migrate = s.index('omarchy-update-system-pkgs'), s.index('omarchy-migrate')
between = s[pkgs + 1:migrate]
assert any(l.startswith('omarchy-notification-send -u critical --sticky --transient Update needs your password') for l in between), between
assert 'omarchy-notification-dismiss Update needs your password' in between, between
PY
(( $(grep -cx 'sudo true' "$SUDO_TEST_LOG") == 2 )) || fail "a lost authorization asks for the password once more" "$(cat "$SUDO_TEST_LOG")"
pass "a lost sudo authorization is re-authenticated before migrations, with a notification that is then dismissed"

reset_boundary
rm -f "$SUDO_TEST_CACHE.refuse"
if REAUTH_FAILS=1 run_update -y; then
  fail "an update whose re-authentication fails must fail"
fi
steps_run | grep -qx 'omarchy-migrate' && fail "a failed re-authentication still ran migrations" "$(cat "$test_tmp/steps")"
grep -q '^omarchy-update-restart unattended=' "$test_tmp/steps" && fail "a failed re-authentication still offered the reboot" "$(cat "$test_tmp/steps")"
grep -qx 'omarchy-notification-dismiss Update needs your password' "$test_tmp/steps" || fail "a failed re-authentication left the sticky notification" "$(cat "$test_tmp/steps")"
# The stub logs start and stop alike: two calls mean the inhibitor was released.
(( $(grep -c '^omarchy-update-stay-awake ' "$test_tmp/steps") == 2 )) || fail "a failed re-authentication left the sleep inhibitor" "$(cat "$test_tmp/steps")"
rm -f "$SUDO_TEST_CACHE.refuse"
pass "a failed re-authentication stops the update before migrations"
