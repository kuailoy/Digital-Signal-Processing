# Lecture 06: Digital Filter Design

- **Part A:** a synthetic sensor signal with a known clean reference. Compare a
  20 Hz low-pass FIR filter with a 20 Hz low-pass IIR filter.
- **Part B:** an audio recording with an added 50 Hz hum, removed with a narrow
  and a wide band-stop filter.

## Files

- Lecture06_digital_filters.m
- results.txt
- figures/
- audio/ (listening files, not submitted)

---

## Part A: Filter a Sensor Signal

Tasks: design the FIR (`fir1`) and IIR (`butter`) low-pass filters, apply them,
and compare in time domain (A1), frequency response (A2), spectra (A3) and
RMSE against the clean signal (A4). A5: design comparison.

## Part B: Reduce a 50 Hz Hum in Audio

Tasks: add a 50 Hz hum, remove it with a narrow (49-51 Hz) and a wide
(45-55 Hz) band-stop filter. Compare waveform (B1), spectrum (B2), notch
responses (B3), 50 Hz amplitude before/after (B4) and a listening test (B5).

---

## Report Questions

1. Why is a 20 Hz low-pass reasonable for Part A, and what does it assume?


2. Which filter gives the better result for these requirements?


3. How would the implementation change for live, low-latency filtering?


4. Why is a narrow band-stop right for a steady 50 Hz hum, and what if it drifts?


5. One limitation and one improvement.


## AI Usage

AI Tool Used:

Prompt:

What AI Suggested:

Did the code work immediately?

What did you modify?

How did you verify the result?
