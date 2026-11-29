# Lecture 09: Noise and Filtering (Lab4)

## Results

### 1. Noise types
![Noise types](figures/1_noise_types.png)

Gaussian noise changes every pixel slightly, so the image looks grainy.
Salt-and-pepper noise turns 5% of the pixels pure black or pure white.

### 2. Quality metrics
MSE is the average squared error against the clean image (lower is better). SNR
compares signal to error in dB (higher is better). Both noisy images start
around 9–12 dB.

### 3–4. Mean, Gaussian and median filters
![Average vs median](figures/4_avg_vs_median.png)
![Zoom](figures/4b_zoom.png)

On salt-and-pepper noise (top row), the mean filter only smears the dots into
grey squares, while the median removes them almost completely. On Gaussian noise
(bottom row), both reduce the grain, but the image gets a bit softer.

### 5. Metrics after filtering

| | Noisy | Mean 3×3 | Gaussian 3×3 | Median 3×3 |
|---|---|---|---|---|
| Salt & pepper: MSE / SNR | 0.0158 / 9.3 dB | 0.0021 / 18.0 dB | 0.0031 / 16.4 dB | **0.0001 / 30.3 dB** |
| Gaussian: MSE / SNR | 0.0096 / 11.5 dB | **0.0013 / 20.3 dB** | 0.0018 / 18.7 dB | 0.0019 / 18.6 dB |

The best filter depends on the noise: median for salt-and-pepper, mean for
Gaussian noise.

## Reflections

1. **Which noise is best removed by the median filter? Why?**
   Salt-and-pepper. Its noisy pixels are rare, extreme values (pure black or
   white). The median ignores extremes and picks the middle value of the
   neighbourhood, so the outliers are thrown away completely: SNR goes from
   9.3 dB to 30.3 dB. A mean filter only spreads them out into grey blotches.
   For Gaussian noise, every pixel is slightly off, so averaging works better.

2. **Why does linear filtering blur edges more?**
   A linear filter averages everything in the window, including pixels from both
   sides of an edge, so the step becomes a ramp. The median picks an actual
   value from one side of the edge, so the edge stays sharp.

3. **How could we design adaptive filters to preserve detail?**
   Change the filtering based on local content: smooth strongly in flat areas
   and lightly near edges. Examples: an adaptive median that only replaces
   pixels detected as outliers, a Wiener filter (`wiener2`) that uses local
   variance, or a bilateral filter that averages only pixels with similar
   brightness.

## AI Usage

AI was used to check the code, run it, and review the results.
