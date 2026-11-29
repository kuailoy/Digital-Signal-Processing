# Lecture 09: Image as a 2D Signal (Lab1)

## Results

### 0. Load and inspect
![Original RGB](figures/0a_original_rgb.png)
![Grayscale](figures/0b_grayscale.png)

The colour image is turned into grayscale. To MATLAB it is now a grid of
384 × 512 numbers (pixel brightness, 0–255), which is a 2D signal.

### 1. Quantization
![Quantization](figures/1_quantization.png)

Each pixel value is rounded to fewer levels: 256, then 64, then 16. At 6 bits it
still looks the same. At 4 bits, smooth areas turn into flat patches (banding).

### 2. Histogram and contrast stretching
![Histograms](figures/2a_histograms.png)
![Contrast stretch](figures/2b_contrast_stretch.png)

The histogram counts how many pixels have each brightness. Most pixels are dark
(the peak near 50). Stretching spreads the mid-tones over the full range, so the
peppers get more contrast, but the darkest and brightest pixels are clipped to
pure black and white.

### 3. Gamma correction
![Gamma](figures/3_gamma.png)

Gamma bends the brightness curve instead of scaling it in a straight line.
γ = 0.6 brightens the dark areas (the cloth folds appear). γ = 1.6 darkens the image.

### 4. Sampling and aliasing
![Sampling and aliasing](figures/4_sampling_aliasing.png)

Keeping only every 10th pixel throws away fine detail. Scaling back up cannot
recover it, so the image becomes blocky with jagged edges.

### 5. Moiré (optional)
![Moire zone plate](figures/5_moire_zone_plate.png)

The rings get finer towards the edge. Shrinking without filtering creates fake
rings and checkerboards (moiré). Blurring first (anti-aliasing) removes the fine
rings cleanly instead.

## Reflections

1. **Bit depth and banding:** Fewer bits means fewer grey levels (8-bit = 256,
   4-bit = 16). A smooth gradient gets rounded into a few flat patches with
   visible jumps between them, which is banding. At ~6-bit the steps are too
   small to see. At ~4-bit the bands are obvious, especially in the dark
   background.

2. **Contrast stretching and the histogram:** The histogram spreads out over the
   full 0–255 range, so mid-tone details (the peppers) are easier to see. The
   cost is that values outside the chosen range are clipped: about 33% of pixels
   became pure black and 2.7% pure white, so shadow and highlight detail is lost.

3. **Why downsampling causes aliasing:** By the Nyquist theorem, a sampled signal
   can only hold frequencies up to half its sampling rate. Keeping only every
   10th pixel lowers that limit 10×. Fine detail above the new limit does not
   just disappear: it folds back as false patterns (jagged edges, blockiness,
   moiré). Low-pass filtering before downsampling prevents this, as the last
   zone-plate panel shows.

## AI Usage

AI was used to check the code, run it, and review the results.
