# Lecture 08: Image Processing

**Selected option:** Option A: Compare denoising filters

**Image:** `rice.png` (MATLAB sample image, Image Processing Toolbox; 256 × 256, 8-bit grayscale), used as the reference image Iref. The image itself is not uploaded.

**Settings:** `rng(42); Id = imnoise(imnoise(Iref,'gaussian',0,0.01),'salt & pepper',0.02);` then three filters, all other options at their defaults:
1. `medfilt2(Id,[3 3])`
2. `imgaussfilt(Id,1.5)`
3. `imgaussfilt(medfilt2(Id,[3 3]),1)`

**Setup:** MATLAB R2026b (26.2 Update 1), Image Processing Toolbox 26.2. Open `analysis.mlx` with this folder as the current folder and click **Run** (takes about 10 s). It writes all figures, the three filtered images and `metrics.csv` to `results/`. `analysis.pdf` is the exported, executed Live Script for reading without MATLAB.

---

## Task 1: Degrade the reference image

The noise adds Gaussian grain to every pixel and sets 2.5 % of the pixels to pure black or white (940 pepper, 716 salt). PSNR drops to 18.09 dB and SSIM to 0.370.

![Full images](results/fig1_full_images.png)

## Task 2: Apply three filters

The filtered images are saved as `results/filter1_median3x3.png`, `results/filter2_gaussian_sigma1p5.png` and `results/filter3_median3x3_gaussian_sigma1.png`.

**Zoom (80 × 80 pixels, rows 141–220, columns 21–100, yellow box above):**

![Zoom 80x80](results/fig2_zoom_80x80.png)

## Task 3: PSNR and SSIM

| Image | PSNR (dB) | SSIM | Outlier pixels (\|error\| > 40) | Gradient ratio |
|---|---|---|---|---|
| Degraded | 18.09 | 0.370 | 12.97 % | 2.23 |
| Median 3×3 | 25.37 | 0.623 | 0.65 % | 1.25 |
| Gaussian σ = 1.5 | 25.75 | 0.692 | 0.31 % | 0.86 |
| **Median 3×3 + Gaussian σ = 1** | **26.37** | **0.705** | **0.25 %** | 0.94 |

*Outlier pixels* are mostly leftover impulses. *Gradient ratio* is the mean gradient magnitude compared with the reference: above 1 means leftover noise grain, below 1 means blur.

![Error maps](results/fig3_error_maps.png)

**Error maps:** The median's error is fine speckle spread over the whole image (leftover Gaussian noise), with the grain edges well preserved. The Gaussian σ = 1.5 error is dominated by bright outlines around every grain, which means the edges are blurred. Median + Gaussian has both, but each is weaker.

**Border effect:** `medfilt2` pads with zeros by default, so the median results have a dark 1-pixel frame (mean border error −19.9 gray levels for the median, −14.0 after the Gaussian). Without the border, the median PSNR rises from 25.37 to 25.57 dB.

## Main conclusion

I prefer the **3×3 median followed by Gaussian σ = 1**. It has the highest PSNR (26.37 dB) and SSIM (0.705) and the fewest leftover impulses. The median removes the salt-and-pepper impulses, and the small Gaussian then smooths the Gaussian noise the median leaves behind, with only slight blur (gradient ratio 0.94).
- **Median alone** removes the impulses and keeps edges sharp, but stays grainy, and a few clustered impulses survive.
- **Gaussian σ = 1.5 alone** looks smooth and even scores slightly higher than the median, but it is the blurriest result: grain edges are smeared and nearby grains start to merge. The impulses are only spread into faint spots, not removed.
- **Median + Gaussian** still leaves some faint mottling in the background and slightly soft grain edges.

## Limitation

The comparison uses one image, one noise realisation (`rng(42)`) and one fixed setting per filter, so the ranking may not hold for other images, noise levels or filter sizes. PSNR and SSIM need a clean reference, which a real noisy photo would not have, and they do not show whether the result is good enough for a later task such as counting grains. In addition, the default zero padding of `medfilt2` penalises both median-based results at the border.

---

## In-class exercises

The six in-class exercises are in `exercises/`.

## AI Usage

I used Claude Code (AI assistant) to help write the Live Script and draft the explanations. I ran the Live Script in MATLAB, checked the figures, zoom and error maps, and compared the PSNR/SSIM table with what I saw in the images.
