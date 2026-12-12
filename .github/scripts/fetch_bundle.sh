#!/usr/bin/env bash
# Fetch the public Animated Reels Kit bundle from Google Drive.
# Google serves a virus-scan interstitial instead of the file when the direct
# download is refused; in that case read confirm + uuid out of the form and retry.
set -uo pipefail

ID="${1:?file id}"
OUT="${2:?output path}"
BASE="https://drive.usercontent.google.com/download?id=${ID}&export=download"

echo "attempt 1: ${BASE}&confirm=t"
curl -L --retry 3 --retry-delay 5 -c /tmp/cj -o "$OUT" "${BASE}&confirm=t" || true

if ! file -b "$OUT" | grep -qi gzip; then
  echo "attempt 1 returned: $(file -b "$OUT")"
  echo "reading the confirm form"
  curl -sL -c /tmp/cj -b /tmp/cj -o /tmp/page.html \
    "https://drive.google.com/uc?export=download&id=${ID}"
  python3 - <<'PY' > /tmp/params
import re
h = open('/tmp/page.html', encoding='utf-8', errors='replace').read()
c = re.search(r'name="confirm"\s+value="([^"]+)"', h)
u = re.search(r'name="uuid"\s+value="([^"]+)"', h)
print((c.group(1) if c else 't'), (u.group(1) if u else ''))
PY
  read -r CONFIRM UUID < /tmp/params
  echo "confirm=${CONFIRM} uuid=${UUID}"
  curl -L --retry 3 --retry-delay 5 -b /tmp/cj -c /tmp/cj -o "$OUT" \
    "${BASE}&confirm=${CONFIRM}&uuid=${UUID}"
fi

file -b "$OUT"
ls -l "$OUT"
file -b "$OUT" | grep -qi gzip || { echo "FAILED: not a gzip archive"; exit 1; }
