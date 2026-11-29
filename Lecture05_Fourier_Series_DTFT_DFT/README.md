# Lecture 05: Fourier Series, DTFT and DFT

MATLAB exercises on how periodic signals are built from harmonics and how the
DFT represents the frequencies of a sampled signal.

**Exercise 3 digit:** d = ___, so f2 = 13.2 + 0.17 * d = ___ Hz.

```
Lecture05_Fourier_Series_DTFT_DFT/
├── README.md
├── exercise-1/   exercise1.m
├── exercise-2/   exercise2.m
├── exercise-3/   exercise3.m
└── exercise-4/   exercise4.m
```

---

## Exercise 1: Build a Square Wave from Harmonics

#### Questions

1. Prediction (before running MATLAB): what will the approximation look like?


2-3. Plot the approximations for H = 1, 3, 9, 25.


4. What changes as H increases?


5. What happens near the sharp transitions?


## Exercise 2: Find Two Frequencies with the FFT

Signal: \(x(t) = 0.8\sin(2\pi 15 t) + 0.4\sin(2\pi 40 t)\), fs = 200 Hz, T = 1 s.

#### Questions

1. Prediction: which frequencies and amplitudes do you expect?


2. Plot the time-domain signal.


3. Plot the single-sided amplitude spectrum.


4. Compare the peaks with the values used to create the signal.


5. What is the frequency-bin spacing?


## Exercise 3: Investigate Spectral Leakage

Second tone at f2 (non-integer cycles), close to 15 Hz.

#### Questions

1. Prediction: what will happen to the f2 peak?


2-3, 5. Plot the 1 s, 4 s and zero-padded spectra.


4. Compare the one-second and four-second spectra.


5. What does zero-padding with `fft(x, 4*length(x))` change?


## Exercise 4: Compare the DTFT and DFT

Signal: \(x[n] = [1, 1, 1, 1]\).

#### Questions

1-3. Plot the DTFT with `fft(x,4)` and `fft(x,64)` on top.


4. Compare the smooth DTFT curve with the DFT values.


5. Why does `fft(x,64)` produce more frequency points? Does it add new samples?


6. Where does the DTFT magnitude become zero?


## AI Usage

AI Tool Used:

Prompt:

What AI Suggested:

Did the code work immediately?

What did you modify?

How did you verify the result?
