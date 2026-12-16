#!/bin/bash

set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/base-test.sh"

if grep -rlE '^(Path[A-Za-z]+|DirectoryNotEmpty)=.*/usr/share/omarchy/migrations' "$ROOT/default/systemd/user" >/dev/null 2>&1; then
  fail "a user unit watches the migration directory again; the notifier must stay login-only"
fi
pass "no unit watches the migration directory, so package updates cannot trigger the notifier"

# Hyprland lives in session.slice/wayland-wm@hyprland.desktop.service. Marking
# any ancestor of that as a kill candidate puts the compositor back in the
# victim pool, which is the crash this whole thing exists to prevent.
oomd_slice="$ROOT/default/systemd/user/app.slice.d/10-oomd.conf"
candidates=$(grep -rlE '^ManagedOOM(MemoryPressure|Swap)=kill' "$ROOT/default/systemd" "$ROOT/etc/systemd" 2>/dev/null || true)
[[ $candidates == "$oomd_slice" ]] ||
  fail "systemd-oomd kill candidacy must be set on app.slice and nowhere else: $candidates"
pass "only user app scopes are systemd-oomd kill candidates"

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT

mock_bin="$tmpdir/bin"
mkdir -p "$mock_bin"
wait_soundwire="$ROOT/bin/omarchy-hw-wait-soundwire"
sdw_dir="$tmpdir/soundwire"
sleep_log="$tmpdir/sleep-calls"

cat >"$mock_bin/sleep" <<SH
#!/bin/bash
printf '%s\n' "\$*" >>"$sleep_log"
/usr/bin/sleep "\$@"
SH
chmod +x "$mock_bin/sleep"

make_sdw_device() {
  local name="$1" status="$2" dev_num="$3" bound="${4:-1}"
  mkdir -p "$sdw_dir/$name"
  printf '%s\n' "$status" >"$sdw_dir/$name/status"
  printf '%s\n' "$dev_num" >"$sdw_dir/$name/device_number"
  if (( bound )); then
    mkdir -p "$sdw_dir/$name/driver"
  else
    rm -rf "$sdw_dir/$name/driver"
  fi
}

: >"$sleep_log"
PATH="$mock_bin:$PATH" OMARCHY_SOUNDWIRE_DEVICES_PATH="$tmpdir/no-soundwire" OMARCHY_SOUNDWIRE_TRIES=5 OMARCHY_SOUNDWIRE_DELAY=0.01 "$wait_soundwire"
[[ ! -s $sleep_log ]] || fail "missing SoundWire bus exits without waiting" "$(<"$sleep_log")"
pass "missing SoundWire bus exits without waiting"

rm -rf "$sdw_dir"
make_sdw_device "sdw:0:0:025d:1321:01:0" "Unattached" "0" 0
: >"$sleep_log"
PATH="$mock_bin:$PATH" OMARCHY_SOUNDWIRE_DEVICES_PATH="$sdw_dir" OMARCHY_SOUNDWIRE_TRIES=5 OMARCHY_SOUNDWIRE_DELAY=0.01 "$wait_soundwire"
[[ ! -s $sleep_log ]] || fail "unbound SoundWire peripheral is skipped without waiting" "$(<"$sleep_log")"
pass "unbound SoundWire peripheral is skipped without waiting"

rm -rf "$sdw_dir"
make_sdw_device "sdw:0:0:025d:1321:01:0" "Attached" "2" 1
make_sdw_device "sdw:0:1:025d:0713:01" "Alert" "1" 1
: >"$sleep_log"
PATH="$mock_bin:$PATH" OMARCHY_SOUNDWIRE_DEVICES_PATH="$sdw_dir" OMARCHY_SOUNDWIRE_TRIES=5 OMARCHY_SOUNDWIRE_DELAY=0.01 "$wait_soundwire"
[[ ! -s $sleep_log ]] || fail "attached and alerting SoundWire peripherals with device numbers return immediately" "$(<"$sleep_log")"
pass "attached and alerting SoundWire peripherals with device numbers return immediately"

rm -rf "$sdw_dir"
make_sdw_device "sdw:0:0:025d:1321:01:1" "Attached" "1" 1
make_sdw_device "sdw:0:0:025d:1321:01:0" "Unattached" "0" 1
: >"$sleep_log"
(
  /usr/bin/sleep 0.05
  printf 'Attached\n' >"$sdw_dir/sdw:0:0:025d:1321:01:0/status"
  printf '2\n' >"$sdw_dir/sdw:0:0:025d:1321:01:0/device_number"
) &
updater_pid=$!
PATH="$mock_bin:$PATH" OMARCHY_SOUNDWIRE_DEVICES_PATH="$sdw_dir" OMARCHY_SOUNDWIRE_TRIES=50 OMARCHY_SOUNDWIRE_DELAY=0.01 "$wait_soundwire"
wait "$updater_pid"
sleeps=$(wc -l <"$sleep_log")
(( sleeps > 0 && sleeps < 49 )) || fail "waits for unattached SoundWire peripheral to enumerate and stops once ready" "sleeps=$sleeps"
pass "waits for unattached SoundWire peripheral to enumerate and stops once ready"

rm -rf "$sdw_dir"
make_sdw_device "sdw:0:0:025d:1321:01:0" "Attached" "0" 1
: >"$sleep_log"
PATH="$mock_bin:$PATH" OMARCHY_SOUNDWIRE_DEVICES_PATH="$sdw_dir" OMARCHY_SOUNDWIRE_TRIES=4 OMARCHY_SOUNDWIRE_DELAY=0.01 "$wait_soundwire"
sleeps=$(wc -l <"$sleep_log")
(( sleeps == 3 )) || fail "attached peripheral without a device number times out cleanly" "sleeps=$sleeps"
pass "attached peripheral without a device number times out cleanly"

wait_camera="$ROOT/bin/omarchy-hw-wait-camera-access"
camera_dt="$tmpdir/camera-dt"
camera_i2c="$tmpdir/camera-i2c"
mkdir -p "$tmpdir/no-media"

cat >"$mock_bin/omarchy-hw-aarch64-qualcomm" <<'SH'
#!/bin/bash
exit 0
SH
chmod +x "$mock_bin/omarchy-hw-aarch64-qualcomm"

make_i2c_client() {
  local client="$1" node="$2" port="$3"
  mkdir -p "$camera_i2c/$client" "$camera_dt/$node"
  if (( port )); then
    mkdir -p "$camera_dt/$node/port"
  fi
  ln -s "$camera_dt/$node" "$camera_i2c/$client/of_node"
}

run_wait_camera() {
  : >"$sleep_log"
  PATH="$mock_bin:$PATH" OMARCHY_MEDIA_DEVICES_PATH="$tmpdir/no-media" OMARCHY_I2C_DEVICES_PATH="$camera_i2c" OMARCHY_CAMERA_ACCESS_TRIES="$1" "$wait_camera"
  sleeps=$(wc -l <"$sleep_log")
}

# Only CCI clients with a port are cameras: a bound camera, a CCI client without
# a port, and a typec mux with ports elsewhere all return without waiting.
rm -rf "$camera_dt" "$camera_i2c"
make_i2c_client 8-0010 soc/cci@ac15000/i2c-bus@1/camera@10 1
mkdir -p "$camera_i2c/8-0010/video4linux/v4l-subdev27"
make_i2c_client 9-0050 soc/cci@ac16000/i2c-bus@0/eeprom@50 0
make_i2c_client 3-0008 soc/geniqup@bc0000/i2c@b8c000/typec-mux@8 1
run_wait_camera 4
(( sleeps == 0 )) || fail "bound CCI camera and non-camera I2C clients return without waiting" "sleeps=$sleeps"
pass "bound CCI camera and non-camera I2C clients return without waiting"

rm -rf "$camera_dt" "$camera_i2c"
make_i2c_client 10-001a soc/cci@ac16000/i2c-bus@1/camera@1a 1
run_wait_camera 4
(( sleeps == 4 )) || fail "CCI camera that never binds times out cleanly" "sleeps=$sleeps"
pass "CCI camera that never binds times out cleanly"

rm -rf "$camera_dt" "$camera_i2c"
make_i2c_client 10-001a soc/cci@ac16000/i2c-bus@1/camera@1a 1
(
  /usr/bin/sleep 0.3
  mkdir -p "$camera_i2c/10-001a/video4linux/v4l-subdev29"
) &
updater_pid=$!
run_wait_camera 50
wait "$updater_pid"
(( sleeps > 0 && sleeps < 49 )) || fail "waits for a CCI camera to get its subdevice and stops once it does" "sleeps=$sleeps"
pass "waits for a CCI camera to get its subdevice and stops once it does"
