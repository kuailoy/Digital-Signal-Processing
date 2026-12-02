# Lecture 08: In-class Exercises

**Images:** `cameraman.tif`, `pout.tif`, `coins.png` (MATLAB sample images, Image Processing Toolbox; not uploaded).

**Setup:** MATLAB R2026b (26.2 Update 1), Image Processing Toolbox 26.2. Open `exercises.mlx` with this folder as the current folder and click **Run** (about 25 s). `exercises.pdf` is the exported, executed Live Script for reading without MATLAB. Noise uses `rng(0)`, so the numbers below are reproducible.

---

## Exercise 1: Pixels and quantization

`cameraman.tif` is 256 × 256, `uint8`. At 4 bit the image still looks normal (slight banding in the sky). At 2 bit details are lost, and at 1 bit only a silhouette is left. Downsampling by 8 without a filter (`I(1:8:end,1:8:end)`) shows aliasing: the tripod legs break into isolated blocks and the grass becomes random blotches. `imresize` filters first and gives smooth averages instead.

## Exercise 2: Degrade an image

Gaussian noise is **additive** and the brightness ramp is **multiplicative**. Salt & pepper *replaces* pixels (impulse noise), and motion blur is a convolution. The median filter fixes the **salt & pepper** noise.

## Exercise 3: Contrast and geometry

`pout.tif` only uses gray levels 74–224 (low contrast). **imadjust** looks best (full range, natural). **histeq** is stronger but harsh. Gamma 0.5 brightens because x^0.5 > x for 0 < x < 1 (mean 110 → 167). Bicubic computes smooth new pixels from a 4 × 4 neighbourhood, while nearest just copies pixels into blocks.

## Exercise 4: Filter and compare

| Filter | Gaussian noise (dB) | Salt & pepper (dB) |
|---|---|---|
| Unfiltered | 20.42 | 18.08 |
| Mean 3×3 | 24.37 | 23.48 |
| Gaussian σ = 1 | **24.80** | 23.99 |
| Median 3×3 | 24.29 | **26.84** |

The Gaussian filter wins (just) for Gaussian noise, and the median wins clearly for salt & pepper. Blurring removes high frequencies (energy above radius 32: 1.89 % → 0.12 %). Motion blur does this only along the 30° motion direction, so the spectrum keeps a bright band perpendicular to it, crossed by dark stripes.

## Exercise 5: Edges

| Result | Edge pixels (nnz) |
|---|---|
| Sobel | 2503 |
| Canny σ = 1 / √2 (default) / 2 / 3 | 7816 / 6544 / 4413 / 2780 |
| Canny on noisy image | 13274 |
| Canny on noisy image after `imgaussfilt(·,2)` | 4265 |

A larger sigma gives fewer, smoother edges but loses fine detail. Noise adds about 6700 false edge pixels. Smoothing removes them, plus about 2300 real fine edges.

## Exercise 6: Segment and measure

Otsu gives 15 objects for 10 coins: the darker coin is only a thin ring with specks inside. **In the listed order (imopen → imfill → bwareaopen), imopen breaks that ring and the coin ends up as a 440 px fragment.** Filling the holes *first* (imfill → imopen → bwareaopen) gives 10 solid coins: 4 small ones (1810–1891 px) and 6 large ones (2510–2753 px). The largest is the bottom-centre coin with 2753 px. No coins touch in this image, so none merge.

## AI Usage

I used Claude Code (AI assistant) to help write the Live Script and draft the answers. I ran the Live Script in MATLAB and checked every figure and table. Checking the coin areas showed that the listed cleaning order destroys the dark coin, so the fill-first order was added for comparison.
