#!/bin/bash
# Keep the Mac awake (even lid closed, on battery) while an external display
# is connected; once media playback stops and input is idle for GRACE seconds,
# allow sleep and put the Mac to sleep.

GRACE=300      # seconds without media and without input before sleeping
INTERVAL=30
LOG=/var/log/display-sleep-guard.log

log() { echo "$(date '+%F %T') $*" >> "$LOG"; }

external_display() {
  # system_profiler stops seeing displays when run from a daemon after a
  # while; ioreg's ProductAttributes is reliable. The built-in panel reports
  # ManufacturerID "00-10-fa" (Apple OUI) or "APP".
  ioreg -lw0 | grep -oE '"ProductAttributes"=\{[^}]*\}' \
    | grep -vE '"ManufacturerID"="(APP|00-10-fa)"' | grep -q .
}

media_playing() {
  pmset -g assertions | grep -v caffeinate | grep -qE \
    "PreventUserIdleDisplaySleep named|Video Wake Lock|Playing audio|audio-out"
}

input_idle() {
  ioreg -c IOHIDSystem | awk '/HIDIdleTime/ {print int($NF/1000000000); exit}'
}

sleep_disabled() {
  [ "$(pmset -g | awk '/SleepDisabled/ {print $2}')" = "1" ]
}

set_disabled() {
  if [ "$1" = 1 ] && ! sleep_disabled; then
    pmset -a disablesleep 1; log "disablesleep 1"
  elif [ "$1" = 0 ] && sleep_disabled; then
    pmset -a disablesleep 0; log "disablesleep 0"
  fi
}

last_active=$(date +%s)
miss=0
log "started"

while true; do
  now=$(date +%s)
  # The display briefly vanishes from ioreg now and then; only treat it as
  # unplugged after 3 consecutive misses (~90 s).
  if external_display; then
    [ "$miss" -gt 0 ] && log "display back after $miss miss(es)"
    miss=0
  else
    miss=$((miss + 1))
    [ "$miss" -le 3 ] && log "display not seen ($miss)"
  fi
  if [ "$miss" -lt 3 ]; then
    if media_playing || [ "$(input_idle)" -lt "$GRACE" ]; then
      last_active=$now
    fi
    if [ $((now - last_active)) -ge "$GRACE" ]; then
      log "no media/input for ${GRACE}s -> sleep"
      set_disabled 0
      pmset sleepnow >/dev/null
      sleep 60
      last_active=$(date +%s)
    else
      set_disabled 1
    fi
  else
    set_disabled 0
    last_active=$now
  fi
  sleep "$INTERVAL"
done
