# Lecture 05: Fourier Series, DTFT and DFT

## Exercise 1: Build a Square Wave from Harmonics

**Prediction:** With more harmonics, the wave should look more and more like a square wave: flatter at the top and bottom, and steeper at the jumps.

![Square wave comparison](exercise-1/square-wave-comparison.png)

**What changes as H increases:** H = 1 is just a sine wave. As H increases, the top and bottom get flatter and closer to +/-1, the ripples become smaller and faster, and the jumps become steeper. At H = 25 it looks very close to a square wave.

**Near the sharp transitions:** There is always a small overshoot next to each jump. Adding harmonics makes it narrower, but it does not get smaller: the peak stays at about 1.18 (max = 1.27, 1.20, 1.18, 1.18 for H = 1, 3, 9, 25). This is the Gibbs phenomenon.

## Exercise 2: Find Two Frequencies with the FFT

**Prediction:** 15 Hz with amplitude 0.8, and 40 Hz with amplitude 0.4.

![Time signal and spectrum](exercise-2/two-frequency-spectrum.png)

**Expected vs measured:**

| | Expected | Measured |
|---|---|---|
| Peak 1 | 15 Hz, 0.8 | 15 Hz, 0.800 |
| Peak 2 | 40 Hz, 0.4 | 40 Hz, 0.400 |

They match exactly, because both frequencies fall exactly on DFT bins (whole number of cycles in 1 s).

**Bin spacing:** N = fs x T = 200 x 1 = 200 samples, so df = fs / N = 200 / 200 = 1 Hz.

## Exercise 3: Investigate Spectral Leakage

**Last digit used:** d = 4, so f2 = 13.2 + 0.17 x 4 = 13.88 Hz.

**Prediction:** 13.88 Hz is not on the 1 Hz grid, so the peak will not be one clean line. Its energy will spread into nearby bins and the peak will be lower than 0.4.

![Leakage comparison](exercise-3/leakage-comparison.png)

**1 s vs 4 s:**
- 1 s: df = 200 / 200 = 1 Hz. The f2 peak shows up at 14 Hz with amplitude about 0.39, and small values leak into the bins around it.
- 4 s: df = 200 / 800 = 0.25 Hz. The bins are closer together, so the peak is placed more accurately (between 13.75 and 14 Hz) and is clearly separated from 15 Hz. It still leaks, because 13.88 Hz is still not exactly on a bin.
- The 15 Hz peak stays clean in both, because 15 Hz is on the grid.

**Zero-padding:** `fft(x, 4*length(x))` also gives points every 0.25 Hz, so the curve looks smoother and shows the sidelobes. But it only adds zeros, not new measurements, so the recording contains no new information. The peaks are still as wide as in the 1 s spectrum and the two tones are not separated better. Only a longer recording (4 s) really improves the frequency resolution.

## Exercise 4: Compare the DTFT and DFT

![DTFT and DFT](exercise-4/dtft-dft-comparison.png)

**4. DTFT vs DFT:** The DTFT is a continuous curve. The DFT values are samples of this curve: all of them lie exactly on it. `fft(x,4)` gives only 4 points (4, 0, 0, 0), which hits the main peak and the zeros, so it hides the shape of the curve. `fft(x,64)` shows the shape clearly.

**5. Why more points with fft(x,64):** `fft(x,64)` pads x with 60 zeros and then samples the DTFT at 64 frequencies (spacing 2*pi/64) instead of 4 (spacing 2*pi/4). It does not add any new samples of the signal. The zeros do not change the DTFT, so we only see the same curve in more detail.

**6. Zeros of the DTFT:** The magnitude is zero at w = +/-pi/2 and +/-pi (multiples of 2*pi/4, except 0).

## AI Usage

I used Claude Code (AI assistant) to help write the MATLAB scripts and draft the explanations. I ran every script myself in MATLAB, checked the plots and the printed values (peak frequencies, amplitudes, bin spacing), and compared them with my predictions.
