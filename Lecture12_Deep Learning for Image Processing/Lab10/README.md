# Lecture 12: Low-Light Enhancement with a Pretrained Network (Lab 10)

Script: `lab10_low_light_enhancement.m` (Image Processing + Deep Learning
Toolbox). Input image: `Example_03.png`. On the first run the script downloads
the pretrained "Learning to See in the Dark" model from MathWorks into the temp
folder.

## Results

### Given setting (darkFactor 0.03, noise 0.002)
![Given](figures/1_result_given.png)

`Example_03.png` is already a real low-light photo (mean brightness 0.046).
Darkening it another 33× leaves almost only noise, so the network has nothing to
recover. The output is a brown, textured blur.

### Middle setting (darkFactor 0.15, noise 0.002)
![Darker 0.15](figures/2_result_darker_0.15.png)

With 5× more light the network brings back the outline of the sign, but the
added noise still dominates.

### My change (darkFactor 1, no added noise, + imadjust)
![Changed](figures/3_result_changed.png)

The real dark image goes in as it is, with no extra darkening and no added
noise. The output is then contrast-stretched with `imadjust`. The sign
("United, 1-800-TOILETS"), the door outline and the edges become clearly
readable. Mean brightness goes from 0.046 to 0.33.

## My change

1. **`darkFactor` 0.03 → 1 and no added noise.** The demo was written for a
   normal-brightness image such as `peppers.png`. My image is already dark, so
   simulating darkness on top of it only destroys information.
2. **Added `imadjust`** after the network, so the restored range fills the full
   brightness scale. I also tried `imsharpen`, but it amplified the leftover noise,
   so I removed it.

**Limitation:** the network expects 4-channel camera RAW data. Here the
grayscale image is just copied into 4 channels, so the colours of the output are
not meaningful (a slight green/brown tint), only its brightness and detail.

## AI Usage

AI was used to check the code, run it, and review the results.
