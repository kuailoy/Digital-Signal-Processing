# Lecture 10: Traditional Filters vs AI Filters (Lab 7)

Script: `Lecture10_lab7_traditional_vs_ai.m` (Image Processing + Deep Learning Toolbox).

## Results

### 1. Setup, Wiener filter and DnCNN
![Wiener vs DnCNN](figures/1_wiener_vs_dncnn.png)

Gaussian noise (σ = 0.04) is added to `cameraman.tif`. The adaptive Wiener
filter smooths flat areas but less at edges. DnCNN is a neural network trained
to predict the noise and subtract it. Both clean the image well; DnCNN keeps
slightly sharper edges.

### 2. Traditional filters
![Traditional filters](figures/2_traditional_filters.png)

Mean, median and Gaussian blur use the same smoothing everywhere, so they also
blur the edges. Wiener adapts to local variance, so it keeps more detail.

### 3. Zoom and what each filter removed
![Zoom and removed](figures/3_zoom_and_removed.png)

The bottom row shows noisy − filtered, which is what each filter took away.
Wiener and DnCNN remove almost pure noise (no structure visible). The median
also removes real detail: the outlines of the camera and tripod show up.

### 4. Quantitative evaluation (σ = 0.04)

| Method | MSE | PSNR (dB) | SSIM | Time (ms) |
|---|---:|---:|---:|---:|
| Noisy image | 0.00154 | 28.14 | 0.632 | – |
| Mean 3×3 | 0.00268 | 25.71 | 0.783 | 49 |
| Median 3×3 | 0.00219 | 26.60 | 0.766 | 322 |
| Gaussian blur σ=0.8 | 0.00187 | 27.28 | 0.824 | 39 |
| Wiener 5×5 | 0.00061 | 32.13 | 0.883 | 60 |
| **AI (DnCNN)** | **0.00054** | **32.64** | **0.900** | 249 |

DnCNN scores best, with Wiener close behind at a quarter of the time. Mean,
median and Gaussian blur even **lower** PSNR compared with the noisy image: at
this low noise level, the error they add by blurring the many sharp edges is
larger than the noise they remove. SSIM still improves, because the image looks
smoother.

### 5. Noise-level sweep
![Noise sweep](figures/4_noise_sweep.png)

At very low noise (σ = 0.02) Wiener is actually better (36.9 vs 35.0 dB). From
σ = 0.04 upwards DnCNN wins, and the gap grows with the noise: at σ = 0.2,
24.8 vs 22.2 dB and SSIM 0.67 vs 0.50.

## Conclusion

- **Mean / Gaussian blur:** fast and simple. Fine for light smoothing, but they
  blur edges.
- **Median:** made for salt-and-pepper noise. On Gaussian noise it is weak and
  removes real detail.
- **Wiener:** the best traditional choice for Gaussian noise. It is fast, and best
  at low noise.
- **DnCNN:** best at medium and high Gaussian noise and keeps detail. It is
  slower, and it only works for the kind of noise it was trained on (grayscale
  Gaussian).

## AI Usage

AI was used to check the code, run it, and review the results.
