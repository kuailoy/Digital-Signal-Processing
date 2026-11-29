# Lecture 12: Studded Tire Checkpoint (Lab 11, final project)

**Objective:** decide, with evidence, whether a classical pipeline, a deep model
(YOLO11n-cls, `best.pt`, not retrained) or a hybrid can tell studded from
non-studded tires reliably, including under motion blur, low light and noise.

**Files**
- `studded_tire_checkpoint.ipynb`: the completed notebook, with all outputs. It
  runs top to bottom on Colab or locally.
- `studded_tire_student_starter.ipynb`: the starter, unchanged.
- `results.csv`: the full results table (classifier × condition × preprocessing).
- `figures/`: the figures used below.
- `data/`: created by the notebook (`original`, `blur`, `lowlight`, `combined`,
  `restored`). It is not committed because it is regenerated from the zip.

Seed 42 everywhere. All parameters were tuned on **validation** only, and the
test set (74 images) was used once.

---

## Part 0: Data audit

![Image grid](figures/p0_image_grid.png)

| Split | Images | Studded | Non-studded |
|---|---:|---:|---:|
| train | 350 | 175 | 175 |
| val | 76 | 38 | 38 |
| test | 74 | 37 | 37 |

The classes are balanced, and the median image size is 261×261. The
near-duplicate check finds 11 pairs across splits (3 of the test images have a
copy in train or val) and 1 pair with conflicting labels. Most non-studded
images are catalogue shots on white, while most studded ones are real-world
close-ups, so a model can take a shortcut.

## Part 1: Classical toolbox and stud detector

![Toolbox](figures/p1_toolbox.png)

Each step on one tire per class: gray → CLAHE (local contrast) → Gaussian 5×5
(smoothing) → Otsu threshold → Canny edges → opening and closing (cleaning the
binary mask).

![Blob boxplot](figures/p1_blob_boxplot.png)
![Works and fails](figures/p1_works_fails.png)

The detector runs CLAHE → white top-hat → threshold → connected components → size
filter. Tuned on validation (`tophat_k=9, min_thr=70, area 10–60`), its blob
count still has an AUC of only 0.55, close to chance. The top-hat marks every
small bright spot (tread edges, gravel, snow, reflections), so busy real-world
photos get many blobs whatever the class. It works only for large, bright studs
on a plain background.

## Part 2 and 3: Classical classifier vs YOLO (test, original images)

| Model | Accuracy [95% CI] | Precision | Recall | F1 | ms/image* |
|---|---|---:|---:|---:|---:|
| Classical (HOG + blob stats → SVM, C = 10) | 0.689 [0.58, 0.80] | 0.684 | 0.703 | 0.693 | 3.5 |
| **YOLO11n-cls** | **0.905 [0.84, 0.96]** | 0.841 | **1.000** | **0.914** | 6.0 |

\*Measured on the local CPU (Apple laptop). A Colab CPU is slower.

![Classical confusion matrix](figures/classical_hog_blobs_svm_test.png)
![YOLO confusion matrix](figures/yolo11n_cls_test_original.png)
![Confident wrong](figures/p3_confident_wrong.png)

All 7 YOLO errors are false positives. The most confident ones are real-world
close-ups of worn non-studded winter tires with stones or reflections in the
tread. YOLO partly learned the photo style instead of the studs.

## Part 4: Degradations

![Degradations](figures/p4_degradations.png)

| Condition | PSNR (dB) | SSIM |
|---|---:|---:|
| blur L=5 | 23.9 | 0.759 |
| blur L=15 | 19.7 | 0.461 |
| blur L=25 | 18.5 | 0.376 |
| blur L=35 | 17.8 | 0.335 |
| dark γ=1.5, σ=5 | 18.6 | 0.836 |
| dark γ=2.5, σ=15 | 12.2 | 0.420 |
| combined (L=15, γ=2, σ=10) | 12.6 | 0.250 |

## Part 5: Restoration

Wiener deconvolution is implemented in the frequency domain, `W = H* / (|H|² + K)`.
K was tuned on validation (blur L=15): best K = 1e-2, at 22.5 dB.

![Wiener](figures/p5_wiener.png)

With the right kernel (L = 15), the edges come back. With a wrong kernel, ripples
appear: assuming 9 leaves part of the blur and adds faint ghost copies; assuming
21 "undoes" blur that isn't there, which gives strong ringing and repeated edges.

![Low light](figures/p5_lowlight.png)

| Condition | PSNR before → after | SSIM before → after |
|---|---|---|
| blur L=5 | 23.9 → 27.8 | 0.759 → 0.922 |
| blur L=15 | 19.7 → 22.3 | 0.461 → 0.740 |
| blur L=25 | 18.5 → 20.1 | 0.376 → 0.624 |
| blur L=35 | 17.8 → 18.8 | 0.335 → 0.548 |
| dark γ=1.5, σ=5 | 18.6 → 19.4 | 0.836 → 0.830 |
| dark γ=2.5, σ=15 | 12.2 → 15.3 | 0.420 → 0.580 |
| combined | 12.6 → 12.3 | 0.250 → 0.302 |

Low-light restoration (inverse gamma → NL-means → CLAHE) brightens the image but
also amplifies the noise, so the result looks grainy. Higher PSNR does not
always mean better classification (see Part 6).

## Part 6: Robustness (test accuracy)

| Condition | YOLO none | YOLO CLAHE | YOLO restore | Classical none | Classical CLAHE | Classical restore |
|---|---:|---:|---:|---:|---:|---:|
| original | **0.905** | 0.878 | – | 0.689 | 0.649 | – |
| blur L=5 | 0.905 | 0.851 | **0.932** | 0.676 | 0.662 | 0.649 |
| blur L=15 | 0.703 | 0.676 | **0.865** | 0.608 | 0.608 | 0.649 |
| blur L=25 | 0.595 | 0.595 | **0.743** | 0.554 | 0.581 | 0.595 |
| blur L=35 | 0.568 | 0.595 | **0.662** | 0.527 | 0.554 | 0.595 |
| dark γ=1.5, σ=5 | **0.865** | 0.851 | 0.811 | 0.676 | 0.595 | 0.649 |
| dark γ=2.5, σ=15 | 0.770 | **0.878** | 0.757 | 0.649 | 0.622 | 0.608 |
| combined | **0.662** | 0.581 | **0.662** | 0.595 | 0.608 | 0.595 |

Precision, recall, F1 and the confidence intervals for every cell are in
`results.csv` and in the notebook.

![Accuracy vs blur](figures/p6_acc_vs_blur.png)

**Hybrid test:**
- **Wiener restoration helps YOLO under motion blur** (L = 15: 0.703 → 0.865,
  the clearest gain, with CIs barely overlapping).
- **CLAHE does nothing or hurts**, except in very dark images (0.770 → 0.878, not
  statistically meaningful).
- **Nothing helps the combined night-time case.**
- With 74 test images, only differences of more than about 10 points are
  meaningful: YOLO vs classical on clean images, and clean vs heavily blurred.

## Part 7: Memo to the city council

![Precision-recall](figures/p7_precision_recall.png)

**To:** City Council, studded-tire pilot · **Subject:** Recommendation for the roadside classifier

**Recommendation.** We recommend the deep-learning model (YOLO11n-cls), combined
with a classical motion-blur correction (Wiener deconvolution) in front of it. On
clean test images YOLO is correct 90.5% of the time (95% interval 84–96%). The
best classical pipeline we built reaches only 68.9% (58–80%), a clear and
statistically meaningful gap. The classical stud detector on its own was not
useful: on real photos it confuses studs with gravel, snow and reflections. The
hybrid adds value in one place. When a car is moving (blur of 15 pixels), YOLO
alone drops to 70%, and with Wiener correction it recovers to 86.5%. Contrast
enhancement (CLAHE) did not reliably help.

**Which error is worse.** A false positive fines an innocent driver, which is
unfair and damages public trust. A false negative only lets one studded tire
pass. We therefore treat false positives as the worse error. This matters,
because all 7 of YOLO's test errors were false positives: worn winter tires
photographed outdoors, with stones or reflections in the tread. On the
validation set, a threshold of 0.476 on YOLO's "studded" score gives 95%
precision. On the test set, however, the same threshold gives only 84%
precision, because 76 validation images are too few to set a threshold reliably.
The precision-recall curve shows that the ranking itself is very good (average
precision 0.99), so a stricter threshold would cut false positives at a moderate
loss of recall. We advise that a fine is never issued automatically: images with
a score between roughly 0.5 and 0.9 should go to a human reviewer, and the
threshold should be re-set on a larger validation set before go-live.

**Where it stops being reliable.** Accuracy stays at about 90% up to 5 pixels of
motion blur and in mild darkness (γ = 1.5: 86.5%). At 15 pixels of blur it is
reliable only with deblurring (86.5%). At 25 pixels or more it falls to 60–74%
even with correction. The night-time case (blur plus darkness plus noise) gives
66%, which is not acceptable for enforcement. The camera therefore needs a short
exposure time and infrared or flash lighting at night. Software alone cannot fix
it.

**Speed.** YOLO needs about 6 ms per image on a laptop CPU (Wiener deconvolution
adds only a few milliseconds). Even a several-times-slower edge computer next to
the camera can handle well over 10 images per second, which is enough for
passing traffic.

**Next data to collect.** (1) Real roadside images from the actual camera, at
real speeds, day and night, labelled by inspectors. The current set is mostly web
photos, and non-studded tires are mostly catalogue shots, which taught the model
a shortcut. (2) More non-studded winter tires photographed in real conditions:
dirty, worn, and wet. (3) A larger test set (at least several hundred images) so
that the differences we measure can be trusted. (4) Removal of the near-duplicate
images found across the current splits.

## AI Usage

AI was used to check the code, run it, and review the results.
