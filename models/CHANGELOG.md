# Model changes

## 2026-12-13

- New model `sepai.int8.bin` with `model.json` (format `sepai-model`, version 1): MobileNetV3-Small trained by
  sep-ai-train (run `sepai-v2_20261212-0508`, best epoch 21), one output `issue`. On the 2,366 test images the
  integer network makes the same alert decision as the float model on 99.8% of them.
- `ATTRIBUTION.md` lists the public datasets used for training and their licences.
