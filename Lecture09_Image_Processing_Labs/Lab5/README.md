# Lecture 09: Edge Detection and Segmentation (Lab5)

## Results

### 1. Sobel and Prewitt
![Sobel and Prewitt](figures/1_sobel_prewitt.png)

Both mark pixels where the brightness changes quickly. They look almost the
same: the main outlines are found, but many lines are broken.

### 2. Canny
![Canny](figures/2_canny.png)

Canny gives thin, connected outlines around each pepper, the cleanest result of
all the detectors.

### 3. Laplacian of Gaussian (LoG)
![LoG](figures/3_log.png)

LoG blurs first and then looks for zero crossings. It finds the most edges
(8386 pixels), including many small ones from texture.

### 4. Otsu threshold
![Otsu](figures/4_otsu.png)
![Otsu histogram](figures/4b_otsu_histogram.png)

Otsu picks one brightness cut-off (0.396, the red line) automatically from the
histogram. Pixels above it become white (the bright peppers and garlic), and
pixels below become black (the dark background).

### 5. Labelled regions
![Labeled regions](figures/5_labeled_regions.png)

Each separate white area in the mask gets its own number and colour: 89 regions.
Touching peppers merge into one region, so a threshold alone does not separate
objects perfectly.

## Reflections

1. **Which operator gives the thinnest, cleanest edges?**
   Canny. Its edges are one pixel wide and form long, continuous contours around
   the peppers. Sobel and Prewitt (nearly identical) give broken edges and miss
   weak ones, and LoG picks up more small, noisy edges.

2. **Why does Canny outperform simple gradient filters?**
   It is a multi-stage process. It first smooths with a Gaussian to reduce
   noise, then computes the gradient, then thins edges to one pixel by keeping
   only local maxima. Finally it uses two thresholds (hysteresis): strong edges
   are kept, and weak edges are kept only if they connect to strong ones. That
   joins real contours and drops isolated noise.

3. **How does Otsu relate to histogram-based thresholding?**
   Otsu picks the threshold automatically from the histogram. It tries every
   grey level and chooses the one that best separates the pixels into two
   groups (largest between-class variance). Here it lands at 0.396, between
   the dark background peak and the brighter peppers.

## AI Usage

AI was used to check the code, run it, and review the results.
