# The model

It starts from the [`mobilenetv3_small_100.lamb_in1k`](https://huggingface.co/timm/mobilenetv3_small_100.lamb_in1k)
weights of [timm](https://github.com/huggingface/pytorch-image-models), Copyright 2019 Ross Wightman, under the Apache
License 2.0 (`LICENSE-timm`). They were changed: given a new output, trained further on the photos below, and turned
into whole numbers for the printer.

# Images in sepai-v3

Public datasets (Roboflow Universe):

- [additive-manufacturing-qa/3dprinting](https://universe.roboflow.com/additive-manufacturing-qa/3dprinting) - Public Domain, 692 images
- [automatisierung-projekt-aajut/3d-ho5at](https://universe.roboflow.com/automatisierung-projekt-aajut/3d-ho5at) - CC BY 4.0, 2490 images
- [cameteam/3d-printing-error-cv8ue](https://universe.roboflow.com/cameteam/3d-printing-error-cv8ue) - MIT, 4267 images
- [defects-of-3d-printing/fdm-sw9eb](https://universe.roboflow.com/defects-of-3d-printing/fdm-sw9eb) - CC BY 4.0, 3850 images
- [detection-y0hrz/3d-print-fail-detection](https://universe.roboflow.com/detection-y0hrz/3d-print-fail-detection) - CC BY 4.0, 2058 images
- [edison-jyxbh/3dprint3](https://universe.roboflow.com/edison-jyxbh/3dprint3) - CC BY 4.0, 1371 images
- [hnnm/3d-printing-defects-eavhn](https://universe.roboflow.com/hnnm/3d-printing-defects-eavhn) - CC BY 4.0, 16131 images
- [hnnm/3dprinting-32nsa](https://universe.roboflow.com/hnnm/3dprinting-32nsa) - Public Domain, 761 images
- [minedorothy/3dprintfail](https://universe.roboflow.com/minedorothy/3dprintfail) - CC BY 4.0, 3111 images
- [wangdada/3d_fdm_faults_detection-krkkr](https://universe.roboflow.com/wangdada/3d_fdm_faults_detection-krkkr) - CC BY 4.0, 379 images

The rest are photos taken by the owner of this project, or sent by printer owners who turned on photo sharing
in sep-ai to train the next model.
