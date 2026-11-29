# Lecture 09: Frequency-Domain Filtering with fft2 (Lab3)

## Results

### 1. Magnitude spectrum
![Spectrum](figures/1_spectrum.png)

The spectrum shows how much of each spatial frequency the image contains. Without
`fftshift`, the strongest part (low frequencies) sits in the corners. With it,
that part moves to the centre, the bright spot.

### 2. Low-pass masks
![Low-pass masks](figures/2_lowpass_masks.png)

A mask is multiplied with the spectrum. White means keep and black means remove.
The ideal mask has a hard edge; the Gaussian fades out gradually.

### 3. Low-pass filtering
![Low-pass results](figures/3_lowpass_results.png)

Both masks blur the image. The ideal mask also adds ripples ("ringing") around
edges. The Gaussian gives a clean blur.

### 4. High-pass
![High-pass](figures/4_highpass.png)

Using the opposite mask (1 − low-pass) removes the smooth areas and keeps only
edges and fine texture.

### 5. Spatial vs frequency-domain Gaussian
![Spatial vs frequency](figures/5a_spatial_vs_frequency.png)
![Spatial vs matched frequency](figures/5b_spatial_vs_matched_frequency.png)

With the given settings, the frequency version is much blurrier (max difference
0.29). σ = 1.2 is measured in pixels and σ = 20 in frequency units, so they are
different filters. With a frequency mask built from the same σ = 1.2, the two
results match (difference 0.002). Filtering in space and in frequency is the
same operation (the convolution theorem).

## Reflections

1. **Why does an ideal low-pass cause ringing (Gibbs phenomenon)?**
   A hard cutoff in frequency (a sharp circle) corresponds to a sinc-like
   kernel in space, which has oscillating side lobes. Convolving with it puts
   ripples next to every edge, which show as ghost outlines in the Ideal LP
   image. The Gaussian mask has no hard edge, so it gives no ringing.

2. **What does fftshift do visually?**
   `fft2` puts the zero frequency (DC) in the corners. `fftshift` swaps the
   quadrants so that DC sits in the centre, with low frequencies near the middle
   and high frequencies at the edges. That makes the spectrum easy to read and
   circular masks easy to build.

3. **When is frequency-domain filtering computationally preferable?**
   When the kernel is large. Spatial convolution costs about K² operations per
   pixel for a K×K kernel, while the FFT route costs about log(MN) per pixel
   whatever the kernel size. It is also the natural choice when the filter is
   designed directly in frequency (ideal masks, notch filters). For small
   kernels like 3×3 or 7×7, spatial filtering is faster.

## AI Usage

AI was used to check the code, run it, and review the results.
