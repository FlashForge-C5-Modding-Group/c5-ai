#!/bin/sh
# OpenCreator install/update: validate the bundled native service and create writable data directories.
set -e
HERE=$(cd "$(dirname "$0")/.." && pwd)
DATA="${OC_PLUGIN_DATA:-$HERE}"

# The native service runs on the printer's X2600, so on a tunneled install it goes on the
# printer, not the SBC.
if [ ! -d /usr/prog/PROGRAM ]; then
    echo "sep-ai: install this on the printer itself (SoC or tunneled), not on the SBC" >&2
    exit 1
fi

for f in c/sep_ai webui/index.html models/sepai-x2600.bin models/sepai.int8.bin models/model.json; do
    [ -f "$HERE/$f" ] || { echo "sep-ai: package file missing: $f" >&2; exit 1; }
done
BIN_DIR=/usr/data/opencreator/sep-ai
BIN="$BIN_DIR/c/sep_ai"
mkdir -p "$BIN_DIR/c"
cp "$HERE/c/sep_ai" "$BIN"
chmod 755 "$BIN"
ln -sfn "$HERE/webui" "$BIN_DIR/webui"
mkdir -p "$DATA/data/frames"

[ -f "$DATA/config.json" ] || cat > "$DATA/config.json" <<'JSON'
{
  "moonraker": "http://127.0.0.1:7125",
  "camera": "",
  "backend": "auto",
  "check_every": 20,
  "warn_at": 0.6,
  "confirm_checks": 3,
  "pause": false,
  "pause_at": 0.8,
  "photo_dir": "",
  "port": 7180,
  "photo_every": 15,
  "save_photo_at": 0.4,
  "keep_frames": 40,
  "keep_alerts": 60,
  "contribute": false,
  "autosend": false,
  "autosend_every": 25,
  "crop_left": 0,
  "crop_right": 0,
  "crop_top": 0,
  "crop_bottom": 0,
  "zoom_check": true,
  "warp_check": false,
  "bed_view": "",
  "zoom_pct": 75,
  "skip_same": true,
  "same_eps": 2.0,
  "max_same_skips": 10,
  "adaptive_interval": true,
  "mid_factor": 2.0
}
JSON

# Keep every payload/data file readable and writable, directories traversable,
# and every script or native entry point executable.
chmod -R a+rwX "$HERE" "$DATA"
chmod a+rwx "$HERE/plugin/"*.sh

echo "sep-ai: web page on port 7180"
