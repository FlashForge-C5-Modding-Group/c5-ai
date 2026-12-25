# Model changes

## 2026-12-25

- Far fewer false alarms: trained further on 923 photos from printers that share them, each checked by hand. On
  printers it was not trained on, false alarms on those photos went from 37% to 4%, and photos of failures it finds
  from 58% to 88% (at a warning level of 0.5). Most of the failure photos show the same few prints, so failures it
  has not seen can still be missed.
- Run `sepai-v3_20261224-2118`. The integer network makes the same alert decision as the float model on all of the
  400 test images it was checked on.

## 2026-12-13

- New model `sepai.int8.bin` with `model.json` (format `sepai-model`, version 1): MobileNetV3-Small trained by
  sep-ai-train (run `sepai-v2_20261212-0508`, best epoch 21), one output `issue`. On the 2,366 test images the
  integer network makes the same alert decision as the float model on 99.8% of them.
- `ATTRIBUTION.md` lists the public datasets used for training and their licences.
