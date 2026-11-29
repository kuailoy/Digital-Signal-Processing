# Lecture 09: Mini Project - Reading a Page under Uneven Light (Lab6)

**Problem:** a printed page (`printedtext.png`, a MATLAB demo image) is lit
strongly from one side. The paper in the dark corner is darker than the text in
the bright area, so one global threshold cannot separate text from paper.

## Results

### 1. Illumination correction
![Illumination correction](figures/1_illumination_correction.png)

A very strong blur removes the text and leaves only the lighting pattern (2nd
panel). Dividing the image by that pattern makes the page evenly lit (3rd), and
a contrast stretch makes the text darker and the paper whiter (4th).

### 2. Threshold before and after
![Threshold before and after](figures/2_threshold_before_after.png)

On the original, one threshold turns the whole dark half black (50% of the page
marked as ink). After correction the same method gives clean text everywhere
(7.9% ink).

### 3. Zoom on the dark area
![Zoom on the dark area](figures/3_zoom_dark_area.png)

In the dark corner the raw threshold gives pure black. After correction the text
is readable, and Canny outlines each letter.

### 4. Spectrum
![Spectrum](figures/4_spectrum.png)

The lighting is a slow change across the page, so it lives at the centre of the
spectrum (low frequencies). The correction weakens that centre while the text
pattern (higher frequencies) stays.

## Report

1. **Pipeline and DSP operations**
   - **Median filter 3×3:** removes noise without blurring the letter edges (non-linear filtering).
   - **Illumination estimate:** a very strong Gaussian low-pass (σ = 30)
     keeps only the slow brightness change across the page. The text is high
     frequency, so it is removed.
   - **Divide by illumination:** light is multiplicative (image = light ×
     paper), so dividing removes it and flattens the page.
   - **Contrast stretch (`imadjust`):** maps the flattened range to the full 0–1 range.
   - **Otsu threshold:** after flattening, the histogram has two clear peaks
     (ink and paper), so one global threshold now works.
   - **Canny edges / spectrum:** the edges outline every character. The
     spectrum shows that the correction mainly changes the low-frequency centre,
     where the illumination lives.

2. **Limitations and possible improvements**
   - σ = 30 is hand-tuned. If it is too small, large letters or headings leak
     into the illumination estimate. If it is too large, fast lighting changes are not removed.
   - Where the light is very dark (the far-left corner), there is little signal
     left, so dividing also amplifies noise and letters there come out thicker and less clean.
   - Improvements: morphological background estimation (`imopen` with a large
     disk), adaptive thresholding (`adaptthresh`), and OCR (`ocr`) to measure how
     readable the result actually is.

## AI Usage

AI was used to check the code, run it, and review the results.
