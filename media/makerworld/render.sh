#!/bin/zsh
# Renders the MakerWorld listing images into media/makerworld/images/.
# Shots (size, panels, camera, copy) live in SHOTS in scene.html; this script
# exports every panel they mention from dist/makerworld/eurorack_blank.scad (the
# file MakerWorld runs, so no watermark), then screenshots each shot.
#
# Needs: openscad (the snapshot cask CI pins), Google Chrome, python3, and
# macOS sips for the downscale. Run from anywhere:
#   media/makerworld/render.sh            # every shot
#   media/makerworld/render.sh styles     # just one
#   QUERY="keyAz=150&keyEl=20" OUT=/tmp/x media/makerworld/render.sh profile   # try lighting
set -euo pipefail

CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
here=${0:A:h}
repo=${here:h:h}
out=${OUT:-$here/images}
work=$(mktemp -d)
trap 'kill ${server:-} 2>/dev/null; rm -rf "$work"' EXIT
mkdir -p "$out"

# Panel specs ("hp:support[:profile][:f]") and shot names, read from SHOTS.
specs=(${(u)$(grep -oE '"[0-9]+:[a-z]+(:(arch|flat))?(:f)?"' "$here/scene.html" | tr -d '"' | cut -d: -f1-3)})
shots=(${@:-$(grep -oE '^  "[a-z0-9x-]+": \{' "$here/scene.html" | cut -d'"' -f2)})

typeset -A done
for spec in $specs; do
  hp=${spec%%:*} rest=${spec#*:}
  sup=${rest%%:*} prof=arch
  [[ $rest == *:* ]] && prof=${rest#*:}
  [[ $prof == f ]] && prof=arch
  f="$hp-$sup-$prof.stl"
  [[ -n ${done[$f]:-} ]] && continue
  openscad -D hp=$hp -D "support=\"$sup\"" -D "profile=\"$prof\"" -o "$work/$f" "$repo/dist/makerworld/eurorack_blank.scad" 2>/dev/null
  done[$f]=1
done
cp "$here/scene.html" "$repo/src/fonts/BarlowCondensed-Bold.ttf" "$work/"

port=$(python3 -c 'import socket; s=socket.socket(); s.bind(("",0)); print(s.getsockname()[1])')
python3 -m http.server $port --directory "$work" >/dev/null 2>&1 &
server=$!
until curl -s "localhost:$port" >/dev/null; do sleep 0.2; done

for shot in $shots; do
  # size from the SHOTS entry: W:<w>, H:<h>
  line=$(grep -E "^  \"$shot\": \{" "$here/scene.html")
  w=$(sed -E 's/.*W:([0-9]+).*/\1/' <<<"$line") h=$(sed -E 's/.*H:([0-9]+).*/\1/' <<<"$line")
  # Render at 2x and downscale: smoother edges and shadows than the renderer's own AA.
  "$CHROME" --headless=new --hide-scrollbars --window-size=$w,$h \
    --force-device-scale-factor=2 --virtual-time-budget=30000 \
    --run-all-compositor-stages-before-draw --user-data-dir="$work/chrome" \
    --screenshot="$work/$shot.png" "http://localhost:$port/scene.html?shot=$shot${QUERY:+&$QUERY}" 2>/dev/null
  sips -z $h $w "$work/$shot.png" --out "$out/$shot.png" >/dev/null
  echo "wrote ${out#$repo/}/$shot.png (${w}x$h)${QUERY:+ with $QUERY}"
done
