# Creator 5 AI

OpenCreator Plugin for the RISC-V core in the x2600, running with almost zero input from the main CPU.

## Install

On the printer, install this repository with OpenCreator's plugin manager:

```sh
oc-plugin install https://github.com/FlashForge-C5-Modding-Group/c5-ai.git
```

Open **http://PRINTER-IP:7180/** after installation. The plugin starts automatically and restarts on boot.

### Tunneled printers

Install it on the printer, not the SBC: it runs on the printer's X2600. It finds the SBC's Moonraker by itself
(`oc-plugin moonraker --find`). If several tunneled printers are on the
network, pick this printer's SBC once with `oc-plugin moonraker --scan`. To use another Moonraker, set
`moonraker` in the settings yourself; it's left alone unless it points at the printer itself.

## Contents

- `c/sep_ai` -- compiled native service and WebUI/photo API
- `models/` -- X2600 firmware `sepai-x2600.bin`, the integer network `sepai.int8.bin` and its `model.json`
- `webui/index.html` -- browser interface
- `plugin/` -- OpenCreator install, launch, and uninstall scripts
- `opencreator-plugin.json` -- plugin manifest

Settings and captured photos are stored outside this repository in OpenCreator's plugin data directory.

## Licence

Everything in this repository is under `LICENSE`. `models/ATTRIBUTION.md` credits the weights the model
starts from (timm, Apache-2.0) and the public datasets it was trained on; `models/CHANGELOG.md` lists model
changes.

### Camera

At every start the plugin finds the camera itself instead of using the snapshot address in Moonraker's webcam
settings, which often doesn't work from the printer (a relative `/webcam/` path, a `.local` name, or none). It
tries the printer's own camera (`http://127.0.0.1:8080`) and then the IP and port of each webcam's stream address,
with `/?action=snapshot` and `/snapshot`, and writes the first that answers to `camera`. If none answers,
`camera` is left as it is.

### Sending photos

Off until you turn it on. **Turn on photo sharing** on the page sends a few camera photos when a print ends; they
train the next model, which is how it learns to make fewer false alarms. The page lists what is sent and what is not,
and you can turn it off at any time.

### Notifications

Add an address under **Notifications** to get a message with the photo when a print looks wrong or was paused:

- an [Apprise](https://github.com/caronc/apprise/wiki) address, like `discord://...`, `tgram://...` or `ntfy://...`.
  The first one installs Apprise on the printer (about 23 MB and three minutes, never during a print);
- or the `http://` address of an [Apprise server](https://github.com/caronc/apprise-api) of your own, like
  `http://192.168.1.5:8000/notify/printer`. Nothing is installed on the printer.

**On a printer with 256 MB, use an Apprise server on another machine.** Apprise on the printer takes about 32 MB for
every message, also during a print, and running out of memory can freeze the printer. The page says so on those printers.

### Crop

By default the full camera frame is scored, matching the model's calibration and evaluation. To exclude the door
frame or another unwanted area, set `crop_left`, `crop_right`, `crop_top` and `crop_bottom` to percentages of the
frame to cut off (default 0, 0, 0, 0). The remaining image is scaled to the model's input the same way as the training photos.

### Zoomed second check

With `zoom_check` on (the default), every full-frame alert candidate gets a second inference on the center 75% of
the image. The alert counts only when the same failure class remains over the warning threshold in that closer view;
the lower of the two scores is used. This filters objects that look suspicious at full-frame scale and gives small
details a closer look. Clear frames need only one inference. The second look reuses the loaded model and its weights;
only the input pixels change. Set `zoom_pct` to change the center area (50-100 percent), or turn `zoom_check` off in
the WebUI to disable the extra inference.

A picture that is only in doubt gets the closer look too: from `doubt_at` (default 0.4) up to `warn_at`. When the
closer view scores `sure_at` (default 0.9) or more, the check counts as a warning, so small failures are found earlier.
Such a check never counts towards pausing.

### Compare with earlier (experimental)

With `rise_check` on (off by default), a check also counts as a warning when it scores 0.3 or more and far above the
checks before it in the same print. It can find a failure the score alone doesn't show yet, but it gives more false
alarms, and it never pauses a print by itself.

### Watch for warping (experimental)

With `warp_check` on (off by default), it also warns when an edge of the print comes up from the plate. It reads the
first layer from the G-code, so it knows where the camera should see the front edges of a flat print at the current
height. It remembers what is there early on, and looks for it again during the print. An edge that is found 1 mm or
more higher than the others, 8 looks in a row, has come up. It warns once per print, in the console and through your
notifications with the photo, and never pauses.

What to expect:

- It finds the bed by itself when the camera sits where a Creator 5 has it. If yours is shifted or turned, see
  [Bed outline](#bed-outline).
- It needs the G-code of a slicer that marks its layers (Orca, PrusaSlicer, Cura).
- It learns from about 4 to 8 mm of height and can warn from about 15 mm, so low prints are not covered.
- It only sees edges that face the camera and aren't hidden. On 47 timelapses of flat prints it could judge 16, and had
  no false alarm. Of lifts of 2.5 mm that were drawn into those, it found 6.
- It has not seen a real warped print yet. If you have one, [tell us](https://discord.gg/RsdkqDtfww) how it went.
- It works on the processor and takes no graphics chip: a look costs little, and there is one for every 0.6 mm at most.

#### Bed outline

For a camera that is shifted or turned. Home the printer, move Z to about 30 mm and turn the light on. Then, on the web
page, press **Adjust** next to **Bed outline** and drag the corners until the green lines lie on the edges of the plate.
**Use this** saves it, **Back to automatic** undoes it. It needs the same lens: a different camera won't fit.

Take your time with it, a few pixels matter. In a test with a camera turned by a few degrees, an exact outline gave no false
alarm on 13 prints, and one that was off by 4 to 5 pixels gave one.

### On HappyScreen

The plugin brings a page and a tile for [HappyScreen](https://opencreatorcfw.github.io/happyscreen/plugins/) 0.9.1 or
newer: what the AI thinks of the print, the camera's picture, **Check now**, how sure it has to be to warn and to pause, and
the switches for pausing and warping.
Turn it on under **Settings**, **HappyPlugins**. To put the tile on a home page, edit the page and add **AI**.

### Warnings, pausing and print history

A failure counts once it shows in `confirm_checks` of the last `2 x confirm_checks - 1` checks at `warn_at` or more,
so one clean check in between doesn't reset it. Then `SET_DISPLAY_TEXT` puts a short note on the printer's screen
and `RESPOND` writes the details to the Mainsail/Fluidd console. The warning clears once `2 x confirm_checks - 1`
checks in a row stay under `warn_at`. With `pause` on, the print is paused the same way from `pause_at` (default 0.8), once per
print.

When a print ends, a summary (checks, highest score, warned/paused) goes to `data/prints.jsonl` (the last 30
prints) and shows under **Recent prints** in the WebUI.
