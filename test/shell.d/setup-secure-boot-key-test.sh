#!/bin/bash

set -euo pipefail

source "$(dirname "$0")/base-test.sh"

helper="$ROOT/bin/omarchy-setup-secure-boot-key"
hook="$ROOT/install/user/first-run/secure-boot-key.hook"
test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT

stub_bin="$test_dir/bin"
mkdir -p "$stub_bin" "$test_dir/dkms"
calls="$test_dir/calls"

# A real certificate, so the queued-key check compares a real SHA-1 fingerprint.
openssl req -new -x509 -newkey rsa:2048 -nodes -days 1 -subj "/CN=test key" \
  -keyout "$test_dir/MOK.priv" -outform DER -out "$test_dir/MOK.der" 2>/dev/null
fingerprint=$(openssl x509 -inform der -in "$test_dir/MOK.der" -noout -fingerprint -sha1)
fingerprint=${fingerprint#*=}

# mokutil answers from SB_STATE, ENROLLED and QUEUED, the way mokutil prints them.
cat >"$stub_bin/mokutil" <<'STUB'
#!/bin/bash
case $1 in
  --sb-state) echo "SecureBoot ${SB_STATE:-enabled}" ;;
  --test-key)
    if [[ ${ENROLLED:-0} == 1 ]]; then echo "$2 is already enrolled"; else echo "$2 is not enrolled"; fi ;;
  --list-new)
    [[ ${QUEUED:-0} == 1 ]] && printf '[key 1]\nSHA1 Fingerprint: %s\n' "${FINGERPRINT,,}" ;;
esac
exit 0
STUB
cat >"$stub_bin/sudo" <<'STUB'
#!/bin/bash
printf 'sudo %s\n' "$*" >>"${CALLS:?}"
STUB
cat >"$stub_bin/omarchy-state" <<'STUB'
#!/bin/bash
printf 'state %s\n' "$*" >>"${CALLS:?}"
STUB
cat >"$stub_bin/gum" <<'STUB'
#!/bin/bash
printf 'gum %s\n' "$*" >>"${CALLS:?}"
exit 1
STUB
cat >"$stub_bin/omarchy-done" <<'STUB'
#!/bin/bash
exit 0
STUB
cat >"$stub_bin/omarchy-notification-send" <<'STUB'
#!/bin/bash
printf 'notify %s\n' "$*" >>"${CALLS:?}"
STUB
chmod +x "$stub_bin"/*

run() {
  : >"$calls"
  CALLS="$calls" FINGERPRINT="$fingerprint" OMARCHY_MOK_CERTIFICATE="$test_dir/MOK.der" \
    OMARCHY_DKMS_DIR="$test_dir/dkms" PATH="$stub_bin:$ROOT/bin:$PATH" "$@"
}

mkdir -p "$test_dir/dkms/xpadneo"

SB_STATE=disabled run "$helper" --needed && fail "Secure Boot off needs no key enrollment"
pass "Secure Boot off needs no key enrollment"

rmdir "$test_dir/dkms/xpadneo"
run "$helper" --needed && fail "no DKMS driver needs no key enrollment"
pass "no DKMS driver needs no key enrollment"
mkdir -p "$test_dir/dkms/xpadneo"

ENROLLED=1 run "$helper" --needed && fail "an enrolled key needs nothing"
pass "an enrolled key needs nothing"

run "$helper" --check || fail "an unenrolled, unqueued key is asked for"
run "$helper" --needed || fail "an unenrolled key is needed"
pass "an unenrolled, unqueued key is asked for"

QUEUED=1 run "$helper" --check && fail "a queued key is not asked for again"
QUEUED=1 run "$helper" --needed || fail "a queued key is still needed until the restart"
pass "a queued key waits for the restart instead of asking again"

# Run from an update, a queued key only marks the restart.
QUEUED=1 run "$helper" --no-restart >/dev/null
grep -qx 'state set reboot-required' "$calls" || fail "a migration marks the restart" "$(cat "$calls")"
! grep -q '^gum ' "$calls" || fail "a migration does not offer its own restart" "$(cat "$calls")"
pass "a migration's enrollment leaves the restart to the update"

# Unqueued: Ubuntu's own prompt is run, and a declined prompt says how to retry.
if run "$helper" >"$test_dir/out"; then
  fail "a declined prompt fails" "$(cat "$test_dir/out")"
fi
grep -qx 'sudo update-secureboot-policy --enroll-key' "$calls" || fail "the prompt is Ubuntu's update-secureboot-policy" "$(cat "$calls")"
grep -q 'omarchy-setup-secure-boot-key' "$test_dir/out" || fail "a declined prompt says how to try again" "$(cat "$test_dir/out")"
pass "the enrollment runs Ubuntu's prompt and says how to retry"

# First login: the hook invites only when there is something to ask.
run bash "$hook"
grep -q '^notify .*omarchy-setup-secure-boot-key' "$calls" || fail "first login invites the enrollment" "$(cat "$calls")"
ENROLLED=1 run bash "$hook"
[[ ! -s $calls ]] || fail "first login stays quiet once the key is enrolled" "$(cat "$calls")"
pass "first login invites the key enrollment only when it is needed"
