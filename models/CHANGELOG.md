# Model changes

## 2026-12-25

- Far fewer false alarms: trained further on 923 photos from printers that share them, each checked by hand. On
  printers it was not trained on, false alarms on those photos went from 37% to 4%, and photos of failures it finds
  from 58% to 88% (at a warning level of 0.5). Most of the failure photos show the same few prints, so failures it
  has not seen can still be missed.

## 2026-12-13

- New model `sepai.int8.bin` with `model.json` (format `sepai-model`, version 1), one output `issue`.
- `ATTRIBUTION.md` lists the public datasets used for training and their licences.
