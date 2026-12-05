#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

test_tmp=$(mktemp -d)
trap 'rm -rf "$test_tmp"' EXIT

mock_path="$test_tmp/pkg-drop-bin"
mkdir -p "$mock_path"

# dpkg-query -W -f='${db:Status-Status}' NAME answers "installed" only for an
# installed package of exactly that name; a virtual package has no status of
# its own, so dpkg-query prints nothing for it and fails.
cat >"$mock_path/dpkg-query" <<'EOF'
#!/bin/bash
case "${!#}" in
  exact-package | provider-package) printf 'installed' ;;
  *) echo "dpkg-query: no packages found matching ${!#}" >&2; exit 1 ;;
esac
EOF

cat >"$mock_path/sudo" <<'EOF'
#!/bin/bash
printf '%s\n' "$*" >"$TEST_TMP/pkg-drop-command"
exit "${TEST_REMOVE_STATUS:-0}"
EOF

chmod +x "$mock_path/dpkg-query" "$mock_path/sudo"

PATH="$mock_path:$PATH" TEST_TMP="$test_tmp" \
  "$ROOT/bin/omarchy-pkg-drop" exact-package virtual-package provider-package exact-package

[[ $(<"$test_tmp/pkg-drop-command") == "apt-get purge -y --autoremove exact-package provider-package" ]] ||
  fail "package removal targets exact installed names only" "actual: $(<"$test_tmp/pkg-drop-command")"
pass "package removal ignores providers and duplicate arguments"

rm -f "$test_tmp/pkg-drop-command"
PATH="$mock_path:$PATH" TEST_TMP="$test_tmp" \
  "$ROOT/bin/omarchy-pkg-drop" virtual-package missing-package
[[ ! -e $test_tmp/pkg-drop-command ]] ||
  fail "nothing installed runs no removal" "actual: $(<"$test_tmp/pkg-drop-command")"
pass "nothing installed runs no removal"

if PATH="$mock_path:$PATH" TEST_TMP="$test_tmp" TEST_REMOVE_STATUS=1 \
  "$ROOT/bin/omarchy-pkg-drop" exact-package; then
  fail "failed package transaction must fail removal"
fi
pass "package removal propagates transaction failures"

# omarchy-pkg-add queues packages when OMARCHY_PKG_DEFER=1 with a queue file,
# and folds the queue into the next install, so every queued package goes in one
# apt transaction. dpkg-query reads the installed list; apt-get records each run.
add_bin="$test_tmp/pkg-add-bin"
mkdir -p "$add_bin"
cat >"$add_bin/dpkg-query" <<'EOF'
#!/bin/bash
pkg="${!#}"
grep -qxF "$pkg" "$TEST_TMP/installed" 2>/dev/null && printf 'installed'
exit 0
EOF
cat >"$add_bin/apt-get" <<'EOF'
#!/bin/bash
[[ $1 == "update" ]] && exit 0
printf '%s\n' "$*" >>"$TEST_TMP/pkg-add-calls"
[[ ${TEST_APT_FAIL:-0} == "1" ]] && exit 100
for arg in "$@"; do
  [[ $arg == -* || $arg == install ]] && continue
  echo "$arg" >>"$TEST_TMP/installed"
done
exit 0
EOF
cat >"$add_bin/sudo" <<'EOF'
#!/bin/bash
exec "$@"
EOF
chmod +x "$add_bin/dpkg-query" "$add_bin/apt-get" "$add_bin/sudo"

printf 'already-installed\n' >"$test_tmp/installed"
queue_file="$test_tmp/pkg-queue"
: >"$queue_file"

PATH="$add_bin:$ROOT/bin:$PATH" TEST_TMP="$test_tmp" OMARCHY_PKG_QUEUE_FILE="$queue_file" OMARCHY_PKG_DEFER=1 \
  "$ROOT/bin/omarchy-pkg-add" pkg-a already-installed pkg-b
PATH="$add_bin:$ROOT/bin:$PATH" TEST_TMP="$test_tmp" OMARCHY_PKG_QUEUE_FILE="$queue_file" OMARCHY_PKG_DEFER=1 \
  "$ROOT/bin/omarchy-pkg-add" pkg-b pkg-c
[[ ! -e $test_tmp/pkg-add-calls ]] || fail "deferred pkg-add must not invoke apt-get immediately"

PATH="$add_bin:$ROOT/bin:$PATH" TEST_TMP="$test_tmp" OMARCHY_PKG_QUEUE_FILE="$queue_file" \
  "$ROOT/bin/omarchy-pkg-add" already-installed pkg-d
[[ $(wc -l <"$test_tmp/pkg-add-calls") == 1 ]] ||
  fail "immediate pkg-add flushes the queue in one apt transaction" "$(<"$test_tmp/pkg-add-calls")"
for pkg in pkg-a pkg-b pkg-c pkg-d; do
  [[ $(tr ' ' '\n' <"$test_tmp/pkg-add-calls" | grep -cxF "$pkg") == 1 ]] ||
    fail "the one apt transaction installs each queued and requested package once" "$(<"$test_tmp/pkg-add-calls")"
done
[[ ! -s $queue_file ]] || fail "queue file must be empty after flush"
pass "pkg-add batches deferred packages into a single apt transaction"

# A failed apt transaction must leave the queues intact instead of truncating them.
cat >"$add_bin/systemctl" <<'EOF'
#!/bin/bash
printf '%s\n' "$*" >>"$TEST_TMP/systemctl-calls"
exit "${TEST_SYSTEMCTL_FAIL:-0}"
EOF
chmod +x "$add_bin/systemctl"

rm -f "$test_tmp/pkg-add-calls" "$test_tmp/systemctl-calls"
printf 'pkg-fail\n' >"$queue_file"
service_queue="$test_tmp/service-queue"
printf 'intel_lpmd.service\nthermald.service\nintel_lpmd.service\n' >"$service_queue"

if PATH="$add_bin:$ROOT/bin:$PATH" TEST_TMP="$test_tmp" TEST_APT_FAIL=1 \
  OMARCHY_PKG_QUEUE_FILE="$queue_file" OMARCHY_SERVICE_QUEUE_FILE="$service_queue" \
  bash -eE "$ROOT/install/helpers/flush-packages.sh" 2>/dev/null; then
  fail "flush-packages.sh must fail when apt-get fails"
fi
[[ $(<"$queue_file") == "pkg-fail" ]] || fail "failed apt transaction must preserve package queue"
[[ ! -e $test_tmp/systemctl-calls ]] || fail "failed apt transaction must not enable queued services"
[[ -s $service_queue ]] || fail "failed apt transaction must preserve service queue"
pass "failed package flush preserves both package and service queues"

# A succeeding flush installs queued packages, enables deduplicated services once,
# and empties both queues.
rm -f "$test_tmp/pkg-add-calls" "$test_tmp/systemctl-calls"
PATH="$add_bin:$ROOT/bin:$PATH" TEST_TMP="$test_tmp" \
  OMARCHY_PKG_QUEUE_FILE="$queue_file" OMARCHY_SERVICE_QUEUE_FILE="$service_queue" \
  bash -eE "$ROOT/install/helpers/flush-packages.sh"
[[ $(<"$test_tmp/pkg-add-calls") == "install -y --no-install-recommends -- pkg-fail" ]] ||
  fail "flush-packages.sh installs queued packages" "$(<"$test_tmp/pkg-add-calls")"
[[ $(<"$test_tmp/systemctl-calls") == "enable intel_lpmd.service thermald.service" ]] ||
  fail "flush-packages.sh enables deduplicated services in one call" "$(<"$test_tmp/systemctl-calls")"
[[ ! -s $queue_file && ! -s $service_queue ]] || fail "successful flush empties both queues"
pass "flush-packages.sh installs queued packages and batches service enablement"

# Queued services are still enabled even when all queued packages are already installed.
rm -f "$test_tmp/pkg-add-calls" "$test_tmp/systemctl-calls"
printf 'already-installed\n' >"$queue_file"
printf 'thermald.service\n' >"$service_queue"
PATH="$add_bin:$ROOT/bin:$PATH" TEST_TMP="$test_tmp" \
  OMARCHY_PKG_QUEUE_FILE="$queue_file" OMARCHY_SERVICE_QUEUE_FILE="$service_queue" \
  bash -eE "$ROOT/install/helpers/flush-packages.sh"
[[ ! -e $test_tmp/pkg-add-calls ]] || fail "already-installed queued packages must not invoke apt-get install"
[[ $(<"$test_tmp/systemctl-calls") == "enable thermald.service" ]] ||
  fail "queued services must still be enabled when packages are already installed"
[[ ! -s $queue_file && ! -s $service_queue ]] || fail "both queues are cleared when packages were already installed"
pass "flush-packages.sh enables queued services when packages are already installed"

# run_logged skips leaves meant for another platform at execution time, while
# hardware/all.sh stays pure run_logged lines so a listing enumerates every leaf.
hw_x86_bin="$test_tmp/platform-x86"
hw_arm_bin="$test_tmp/platform-arm"
mkdir -p "$hw_x86_bin" "$hw_arm_bin"
printf '#!/bin/bash\n[[ ${1:-} == -m ]] && { echo x86_64; exit 0; }\nexec /usr/bin/uname "$@"\n' >"$hw_x86_bin/uname"
printf '#!/bin/bash\n[[ ${1:-} == -m ]] && { echo aarch64; exit 0; }\nexec /usr/bin/uname "$@"\n' >"$hw_arm_bin/uname"
printf '#!/bin/bash\necho aarch64\n' >"$hw_arm_bin/omarchy-hw-platform"
chmod +x "$hw_x86_bin/uname" "$hw_arm_bin/uname" "$hw_arm_bin/omarchy-hw-platform"

list_hw_executed() {
  local bin_dir=$1
  PATH="$bin_dir:$ROOT/bin:$PATH" OMARCHY_INSTALL="$ROOT/install" \
    bash -c '
      source "$OMARCHY_INSTALL/helpers/logging.sh"
      run_logged() {
        omarchy_skip_leaf "$1" && return 0
        printf "%s\n" "${1#"$OMARCHY_INSTALL"/}"
      }
      source "$OMARCHY_INSTALL/hardware/all.sh"
    '
}

list_hw_enumerated() {
  local bin_dir=$1
  PATH="$bin_dir:$ROOT/bin:$PATH" OMARCHY_INSTALL="$ROOT/install" \
    bash -c 'run_logged() { printf "%s\n" "${1#"$OMARCHY_INSTALL"/}"; }; source "$OMARCHY_INSTALL/hardware/all.sh"'
}

hw_x86=$(list_hw_executed "$hw_x86_bin")
hw_arm=$(list_hw_executed "$hw_arm_bin")
hw_enum=$(list_hw_enumerated "$hw_x86_bin")

[[ $hw_x86 == "$hw_enum" ]] || fail "x86 execution runs every leaf the distro ships (it builds for amd64 only)" "$(diff <(echo "$hw_enum") <(echo "$hw_x86"))"
grep -qx 'hardware/amd/rocm.sh' <<<"$hw_x86" || fail "x86 execution must keep AMD ROCm leaf"
grep -qx 'hardware/intel/lpmd.sh' <<<"$hw_x86" || fail "x86 execution must keep Intel lpmd leaf"
grep -qx 'hardware/apple/fix-brcmfmac-supplicant.sh' <<<"$hw_x86" || fail "x86 execution must keep Intel Apple Broadcom leaf"
! grep -qx 'hardware/amd/rocm.sh' <<<"$hw_arm" || fail "aarch64 execution must skip AMD leaves"
! grep -qx 'hardware/intel/lpmd.sh' <<<"$hw_arm" || fail "aarch64 execution must skip Intel leaves"
pass "run_logged skips non-matching platform leaves while preserving full enumeration"

# install/hardware/amd/rocm.sh queues ROCm GPU tools, under Ubuntu's names, only on
# x86_64 machines with an AMD GPU.
rocm_pci_amd="$test_tmp/pci-amd"
rocm_pci_nvidia="$test_tmp/pci-nvidia"
mkdir -p "$rocm_pci_amd/0000:c4:00.0" "$rocm_pci_nvidia/0000:01:00.0"
printf '0x1002\n' >"$rocm_pci_amd/0000:c4:00.0/vendor"
printf '0x1586\n' >"$rocm_pci_amd/0000:c4:00.0/device"
printf '0x038000\n' >"$rocm_pci_amd/0000:c4:00.0/class"
printf '0x10de\n' >"$rocm_pci_nvidia/0000:01:00.0/vendor"
printf '0x2684\n' >"$rocm_pci_nvidia/0000:01:00.0/device"
printf '0x030000\n' >"$rocm_pci_nvidia/0000:01:00.0/class"

rocm_queue="$test_tmp/rocm.queue"
: >"$rocm_queue"
OMARCHY_PCI_DEVICES_PATH="$rocm_pci_amd" OMARCHY_PKG_QUEUE_FILE="$rocm_queue" \
  PATH="$hw_x86_bin:$ROOT/bin:$PATH" bash -euo pipefail -c 'source "$1"' bash "$ROOT/install/hardware/amd/rocm.sh"
[[ $(tr '\n' ' ' <"$rocm_queue") == "rocminfo amd-smi rocm-smi " ]] ||
  fail "amd/rocm.sh queues ROCm GPU tools on x86_64 AMD GPU" "$(cat "$rocm_queue")"

: >"$rocm_queue"
OMARCHY_PCI_DEVICES_PATH="$rocm_pci_nvidia" OMARCHY_PKG_QUEUE_FILE="$rocm_queue" \
  PATH="$hw_x86_bin:$ROOT/bin:$PATH" bash -euo pipefail -c 'source "$1"' bash "$ROOT/install/hardware/amd/rocm.sh"
[[ ! -s $rocm_queue ]] || fail "amd/rocm.sh skips non-AMD GPUs" "$(cat "$rocm_queue")"

# The Navi 31 HDMI audio function carries the AMD vendor ID but is not a GPU.
rocm_pci_amd_audio="$test_tmp/pci-amd-audio"
mkdir -p "$rocm_pci_amd_audio/0000:03:00.1"
printf '0x1002\n' >"$rocm_pci_amd_audio/0000:03:00.1/vendor"
printf '0xab30\n' >"$rocm_pci_amd_audio/0000:03:00.1/device"
printf '0x040300\n' >"$rocm_pci_amd_audio/0000:03:00.1/class"
: >"$rocm_queue"
OMARCHY_PCI_DEVICES_PATH="$rocm_pci_amd_audio" OMARCHY_PKG_QUEUE_FILE="$rocm_queue" \
  PATH="$hw_x86_bin:$ROOT/bin:$PATH" bash -euo pipefail -c 'source "$1"' bash "$ROOT/install/hardware/amd/rocm.sh"
[[ ! -s $rocm_queue ]] || fail "amd/rocm.sh skips an AMD function that is not a GPU" "$(cat "$rocm_queue")"

: >"$rocm_queue"
OMARCHY_PCI_DEVICES_PATH="$rocm_pci_amd" OMARCHY_PKG_QUEUE_FILE="$rocm_queue" \
  PATH="$hw_arm_bin:$ROOT/bin:$PATH" bash -euo pipefail -c 'source "$1"' bash "$ROOT/install/hardware/amd/rocm.sh"
[[ ! -s $rocm_queue ]] || fail "amd/rocm.sh skips aarch64 machines" "$(cat "$rocm_queue")"
pass "install/hardware/amd/rocm.sh queues ROCm GPU tools only on x86_64 AMD GPUs"
