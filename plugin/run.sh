#!/bin/sh
# OpenCreator plugin service: runs sep-ai. oc-plugin restarts it if it exits.
# Settings and photos live in the writable data folder; the binary, WebUI and models ship with the plugin.
HERE=$(cd "$(dirname "$0")/.." && pwd)
DATA="${OC_PLUGIN_DATA:-$HERE}"
CONF="$DATA/config.json"
OC_PLUGIN=/usr/data/opencreator/plugin-manager/oc-plugin
export SEP_AI_HOME="$DATA"
export SEP_AI_MODELS="$HERE/models"

BIN=/usr/data/opencreator/sep-ai/c/sep_ai

# The binary runs from outside the plugin folder so an update can replace it while it runs.
# Updates from Fluidd/Mainsail (git pull or Recover) never run the install script, so copy the
# checkout's binary out whenever it's missing or differs from the one there.
if [ -f "$HERE/c/sep_ai" ] && ! cmp -s "$HERE/c/sep_ai" "$BIN"; then
    mkdir -p "$(dirname "$BIN")" && cp "$HERE/c/sep_ai" "$BIN.new" && chmod 755 "$BIN.new" \
        && mv -f "$BIN.new" "$BIN" \
        && echo "sep-ai: copied the binary to $BIN from the plugin folder"
fi

if [ ! -f "$BIN" ]; then
    echo "sep-ai: external binary is missing: $BIN (and $HERE/c/sep_ai is gone too; reinstall the plugin)" >&2
    exit 1
fi

if [ ! -x "$BIN" ]; then
    chmod 755 "$BIN" || {
        echo "sep-ai: unable to restore executable permissions" >&2
        exit 1
    }
    echo "sep-ai: executable permissions restored."
fi

# The page is served from the plugin checkout through this link, which the binary finds at
# <its folder>/../webui; make it again if a checkout arrived without the install script running
# (older installs had no link, or a folder there). e98d556 put it one level too deep: remove that.
LINK="$(dirname "$(dirname "$BIN")")/webui"
[ -L "$(dirname "$BIN")/webui" ] && rm -f "$(dirname "$BIN")/webui"
if [ ! -f "$LINK/index.html" ] && [ -f "$HERE/webui/index.html" ]; then
    [ -L "$LINK" ] || rm -rf "$LINK"
    ln -sfn "$HERE/webui" "$LINK" && echo "sep-ai: linked the web page at $LINK"
fi


setting() { sed -n "s|.*\"$1\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*|\1|p" "$CONF" | head -n 1; }
set_setting() { sed -i "s|\"$1\"[[:space:]]*:[[:space:]]*\"[^\"]*\"|\"$1\": \"$2\"|" "$CONF"; }

# Tunneled printer: Klipper and Moonraker are on the SBC. Unless config.json already points
# somewhere else, find the SBC; until it answers, wait and let oc-plugin start this again.
if [ "$OC_TUNNELED" = 1 ] && [ -f "$CONF" ]; then
    case $(setting moonraker) in
        ""|http://127.0.0.1*|http://localhost*)
            url=$(sh "$OC_PLUGIN" moonraker --find)
            case $? in
                0) set_setting moonraker "$url"
                   echo "sep-ai: using the SBC's Moonraker at $url" ;;
                2) echo "sep-ai: several tunnel SBCs found; pick this printer's with: oc-plugin moonraker --scan" >&2
                   sleep 60; exit 1 ;;
                *) echo "sep-ai: no tunnel SBC found yet; trying again" >&2
                   sleep 30; exit 1 ;;
            esac ;;
    esac
fi

# The camera: always taken straight from the camera itself, never from Moonraker's webcam
# entry, whose snapshot address often doesn't work from the printer (a relative /webcam/
# path nginx doesn't serve, a .local name, or none at all). First the printer's own camera,
# then the IP and port of each webcam's stream address, which a browser already shows.
# Whichever answers is written to camera at every start; if none does, it's left as is.
camera_hosts() {
    echo http://127.0.0.1:8080
    mr=$(setting moonraker)
    wget -q -T 5 -O - "${mr:-http://127.0.0.1:7125}/server/webcams/list" 2>/dev/null |
        grep -o '"\(stream\|snapshot\)_url": *"https\{0,1\}://[^/"]*' |
        sed 's|.*"\(https\{0,1\}://[^/"]*\)$|\1|'
}
if [ -f "$CONF" ]; then
    found=
    for host in $(camera_hosts | awk '!seen[$0]++'); do
        for path in "/?action=snapshot" /snapshot; do
            if wget -q -T 3 -O /dev/null "$host$path" 2>/dev/null; then
                found=$host$path
                break 2
            fi
        done
    done
    if [ -n "$found" ]; then
        [ "$(setting camera)" = "$found" ] || set_setting camera "$found"
        echo "sep-ai: camera at $found"
    else
        echo "sep-ai: no camera answered; keeping camera '$(setting camera)'" >&2
    fi
fi

# Fluidd/Mainsail updates don't restart plugins: when the checkout's binary changes, stop the
# running one so oc-plugin starts this script again, which copies the new binary out.
PARENT=$$
(
    while sleep 60; do
        kill -0 "$PARENT" 2>/dev/null || exit 0
        if [ -f "$HERE/c/sep_ai" ] && ! cmp -s "$HERE/c/sep_ai" "$BIN"; then
            echo "sep-ai: the plugin was updated; restarting to use the new version"
            kill "$PARENT"
            exit 0
        fi
    done
) &

exec "$BIN"
