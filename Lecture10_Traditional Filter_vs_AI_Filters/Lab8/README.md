# Lecture 10: Hybrid Traditional + AI Pipeline (Lab 8)

Script: `Lecture10_lab8_hybrid_pipeline.m` (Image Processing + Deep Learning
Toolbox; SqueezeNet is included in the Deep Learning Toolbox).

Note: `squeezenet` and `classify` from the given code are deprecated, so the
script uses the current `imagePretrainedNetwork("squeezenet")` + `predict`.

## Results

### 1–3. K-means segmentation → SqueezeNet
![Hybrid pipeline](figures/1_hybrid_pipeline.png)

K-means groups the pixels into 2 colour clusters (using only the a*/b* colour
channels). The cluster that does not touch the image border is taken as the
object; the original code's fixed "cluster 2" is arbitrary. The background is
set to black, and the result is resized to 227×227 for SqueezeNet.

### 4. Comparing different inputs
![Input comparison](figures/2_input_comparison.png)

| Input to SqueezeNet | Top-1 prediction | Confidence |
|---|---|---:|
| Original (no segmentation) | **bell pepper** | 41.7% |
| K-means K=2 (as given) | sea slug | 32.8% |
| K=2, cleaned mask (largest object) | anemone fish | 16.9% |
| K=2, cleaned + cropped | candle | 16.4% |
| **K=3, only background removed** | **bell pepper** | **44.8%** |

With K = 2, K-means splits **warm colours from cool colours**, not object from
background. The green peppers and the garlic end up in the "background" with the
purple cloth, and what remains is red and orange shapes on black. SqueezeNet
then guesses sea slug, anemone fish or candle. With K = 3, only the purple cloth
is removed and all the vegetables are kept, and the network gives the right
answer with higher confidence than on the original.

## Conclusion: does the hybrid pipeline improve the result?

Only when the traditional step is done right. A good segmentation (K = 3,
background only) removes distraction and raises the confidence (41.7% → 44.8%).
A poor one (K = 2, as given) cuts away parts of the object and changes the
colours the network relies on, which makes the result **worse** than doing no
segmentation at all. A hybrid pipeline is only as good as its weakest step, and
a black background is also unusual for a network trained on natural photos.

## AI Usage

AI was used to check the code, run it, and review the results.
