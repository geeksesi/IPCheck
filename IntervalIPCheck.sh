#!/bin/sh
# pbr-geo-watch.sh — monitor external country code and ensure PBR is up
# Dependencies: wget (or curl), logger, busybox/ash, OpenWrt init scripts

# ==== CONFIG ====
URL="https://bagngynkda.lexoyacloud.ir/"
# =================

send_tg() {
  msg="$1"
  notify-send "$msg"
}

# Fetch JSON
JSON=""
if command -v wget >/dev/null 2>&1; then
  JSON="$(wget -qO- "$URL")"
elif command -v curl >/dev/null 2>&1; then
  JSON="$(curl -fsS "$URL" 2>/dev/null)"
fi

[ -z "$JSON" ] && {
  exit 1
}

# Parse simple JSON fields (avoid jq dependency)
# Expected: {"ip":"A.B.C.D","location":{"countryCode":"XX"}}
IP="$(echo "$JSON" | sed -n 's/.*"ip"[[:space:]]*:[[:space:]]*"\([^"]\+\)".*/\1/p')"
CC="$(echo "$JSON" | sed -n 's/.*"countryCode"[[:space:]]*:[[:space:]]*"\([A-Za-z][A-Za-z]\)".*/\1/p')"

[ -z "$CC" ] && {
  exit 1
}

if [ "$CC" != "IR" ]; then
  # Notify and check PBR
  MSG="⚠️ External check: country=${CC}, ip=${IP:-unknown}. Ensuring PBR is running…"
  notify "$MSG"
  else
  fi
else
  # CC == IR — all good, clear any stale lock
  [ -f "$STARTING_LOCK" ] && rm -f "$STARTING_LOCK"
fi

exit 0
