# Lecture 09: 2D Convolution & FIR Filters (Lab2)

## Results

### 1. Impulse response
![Impulse response](figures/1_impulse_response.png)

Filtering an image that is a single bright dot shows the filter itself. The
3×3 average spreads the dot into a 3×3 square of equal values (1/9 each).

### 2. Low-pass: box vs Gaussian
![Box vs Gaussian](figures/2_lowpass_box_vs_gauss.png)
![Frequency response](figures/2b_frequency_response.png)

All three filters blur, and the 7×7 box blurs most. The plot shows why the
Gaussian is nicer: the box lets some high frequencies back through (the bumps),
while the Gaussian falls off smoothly.

### 3. Unsharp masking
![Unsharp masking](figures/3_unsharp_masking.png)

Subtracting a blurred copy from the original leaves only the fine detail (the
mask). Adding that detail back on top of the original makes the image look
sharper.

### 4. Edges: Sobel and Laplacian
![Sobel and Laplacian](figures/4_edges_sobel_laplacian.png)

Sobel Gx finds vertical edges and Gy finds horizontal ones. Combined, they give
all edges. The Laplacian also finds edges, but it is more sensitive to noise.

### 5. Correlation vs convolution
Convolution is correlation with the kernel flipped. `conv2` and
`imfilter(...,'conv')` give the same result (difference 3e-16). For a symmetric
kernel like the box, the flip changes nothing. For Sobel, it flips the sign.

### 6. Boundary handling
![Boundary handling](figures/6_boundary_handling.png)
![Boundary handling, large kernel](figures/6b_boundary_handling_large_kernel.png)

At the image border the filter needs pixels that don't exist. With a 7×7 kernel
the effect is hard to see, so the 31×31 version shows it: zeros adds a dark frame,
replicate and symmetric look natural, and circular brings in the opposite side.

## Reflections

1. **Why is a Gaussian preferred over a large box low-pass?**
   A box has sharp edges, so its frequency response has side lobes (the bumps
   in the frequency-response plot). Some high frequencies leak through, and some
   come out with flipped sign, which leaves blocky artifacts. A Gaussian falls
   off smoothly in both space and frequency with no side lobes, so the blur
   looks natural.

2. **What does separability do for computational cost?**
   A separable kernel can be applied as one 1D pass along the rows followed by
   one along the columns. For a 7×7 kernel, that is 14 multiplies per pixel
   instead of 49 (2N instead of N²). The result is identical (max difference
   4e-16).

3. **How do boundary modes change corners/edges?**
   The filter needs pixels outside the image, and each mode invents them
   differently. **Zeros** pads with black, so the borders get dark.
   **Replicate** repeats the edge pixel, and **symmetric** mirrors the image;
   both keep the borders natural. **Circular** wraps around, so the opposite
   side bleeds in (the bottom shows at the top). The larger the kernel, the
   wider the affected border.

## AI Usage

AI was used to check the code, run it, and review the results.
