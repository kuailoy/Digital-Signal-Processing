# Digital Signal Processing (2026)

Coursework for the Digital Signal Processing course (2026). It starts with 1D
signals (sampling, convolution, the Z-transform, Fourier analysis and filter
design) and moves on to audio, 2D image processing, and combining classical DSP
with AI models.

Each lecture is a self-contained folder with the code, the figures it produces,
and a `README.md` holding the task, the results and the answers to the
assignment questions.

---

## Contents

### Signals (1D)

| # | Topic | Folder |
|---|---|---|
| 01 | Signal visualization in MATLAB | `Lecture01_Signal_Visualization/` |
| 02 | Sampling and aliasing | `Lecture02_Sampling_and_Aliasing/` |
| 03 | Convolution and moving-average filtering | `Lecture03_Convolution_and_Filtering/` |
| 04 | Z-transform and sample delays | `Lecture04_Z-transform_and_Sample_Delays/` |
| 05 | Fourier series, DTFT and DFT | `Lecture05_Fourier_Series_DTFT_DFT/` |
| 06 | Digital filter design (FIR vs IIR, notch) | `Lecture06_Digital_Filter_Design/` |
| 07 | Audio signal processing and AI for audio | `Lecture07_Audio_Signal_Processing_and_AI/` |

### Images (2D)

| # | Topic | Folder |
|---|---|---|
| 08 | Image processing: denoising filters + in-class exercises | `Lecture08_Image_Processing/` |
| 09 | Image processing labs 1-6 | `Lecture09_Image_Processing_Labs/` |
| 10 | Traditional filters vs AI (labs 7-8) | `Lecture10_Traditional Filter_vs_AI_Filters/` |
| 11 | Image preprocessing: tire stud detector (lab 9) | `Lecture11_Image_Signals_Preporocessing/` |
| 12 | Deep learning: low-light enhancement (lab 10), studded tire final project (lab 11) | `Lecture12_Deep Learning for Image Processing/` |

---

## Requirements

- MATLAB R2026b. Lecture 06 needs the Signal Processing Toolbox; Lectures 08-11
  need the Image Processing Toolbox; Lecture 10 also needs the Deep Learning
  Toolbox (and the SqueezeNet model add-on).
- Lecture 07 uses Python (numpy, scipy, matplotlib, pandas, librosa, soundfile).
- Lecture 12: Lab 10 needs the Deep Learning Toolbox; Lab 11 uses Python
  (OpenCV, scikit-image, scikit-learn, Ultralytics).

Each lecture's README gives the exact command and any extra setup.
