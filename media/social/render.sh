#!/bin/zsh
# Renders the GitHub social preview card to media/social/social-preview.png.
# Upload it by hand afterwards (Settings -> General -> Social preview); GitHub
# has no API for it.
#
# Needs: openscad (the snapshot cask CI pins), Google Chrome, python3, and
# macOS sips for the downscale. Run from anywhere:
#   media/social/render.sh                # the card
#   media/social/render.sh "cd=600&el=20" # try other camera/light values (see D in scene.html)
#
# The panels and their support styles are set here; the scene lays out
# whatever p<HP>.stl files it is told about, in this order.
set -euo pipefail

PANELS=(1:default 2:default 6:grid 8:diamond 10:isogrid 14:honeycomb)
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

here=${0:A:h}
repo=${here:h:h}
work=$(mktemp -d)
trap 'kill ${server:-} 2>/dev/null; rm -rf "$work"' EXIT

hps=()
for spec in $PANELS; do
  hp=${spec%%:*} style=${spec#*:}
  args=(-D hp=$hp)
  [[ $style != default ]] && args+=(-D "support=\"$style\"")
  openscad $args -o "$work/p$hp.stl" "$repo/src/eurorack_blank.scad" 2>/dev/null
  hps+=$hp
done
cp "$here/scene.html" "$repo/src/fonts/BarlowCondensed-Bold.ttf" "$work/"

port=$(python3 -c 'import socket; s=socket.socket(); s.bind(("",0)); print(s.getsockname()[1])')
python3 -m http.server $port --directory "$work" >/dev/null 2>&1 &
server=$!
until curl -s "localhost:$port" >/dev/null; do sleep 0.2; done

query="panels=${(j:,:)hps}${1:+&$1}"
# Render at 2x and downscale: smoother edges and shadows than the renderer's own AA.
"$CHROME" --headless=new --hide-scrollbars --window-size=1280,640 \
  --force-device-scale-factor=2 --virtual-time-budget=20000 \
  --run-all-compositor-stages-before-draw --user-data-dir="$work/chrome" \
  --screenshot="$work/card2x.png" "http://localhost:$port/scene.html?$query" 2>/dev/null
sips -z 640 1280 "$work/card2x.png" --out "$here/social-preview.png" >/dev/null

echo "wrote $here/social-preview.png ($(( $(stat -f%z "$here/social-preview.png") / 1024 )) KB)"
