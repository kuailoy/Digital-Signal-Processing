# Filtering Assignment: Sensor Signal and 50 Hz Audio Hum

**Setup:** MATLAB R2026b, Signal Processing Toolbox 26.2 (R2026b Update 2). Script: `filter_assignment.m` (runs top to bottom, opens Figures 1–6, prints all numbers).

## Part A: Filter a Sensor Signal

**Filters:** both low-pass with fc = 20 Hz, so Wn = 20 / 500 = 0.04 (MATLAB measures frequency relative to Nyquist = Fs/2 = 500 Hz).
- FIR: `fir1(60, Wn)`, 61 coefficients
- IIR: `butter(4, Wn)`, 5 + 5 coefficients

Both are applied with `filtfilt` (forward + backward). The delays cancel, so there is no phase shift, but the magnitude is applied twice (dB doubled).

### Time domain

![Time domain comparison](figures/fig1.png)

**Observation:** The IIR output lies almost on the clean signal. The FIR output has the right shape but lower peaks, because it already cuts part of the 12 Hz component. Neither output is shifted in time, because `filtfilt` removed the delay.

### Frequency responses

![Frequency responses](figures/fig2.png)

| Frequency | FIR single pass | IIR single pass | FIR with filtfilt | IIR with filtfilt |
|---|---|---|---|---|
| 5 Hz (wanted) | −0.31 dB | −0.00 dB | −0.62 dB | −0.00 dB |
| 12 Hz (wanted) | −1.81 dB | −0.07 dB | −3.63 dB | −0.14 dB |
| 20 Hz (cutoff) | −5.27 dB | −3.01 dB | −10.5 dB | −6.02 dB |
| 50 Hz (hum) | −56.4 dB | −32.1 dB | −113 dB | −64.2 dB |
| 137 Hz | −58.1 dB | −69.1 dB | −116 dB | −138 dB |

**Cutoff:** The IIR is exactly −3 dB at 20 Hz and flat below it. The FIR is already −3 dB at 15.3 Hz: `fir1` puts its cutoff at the −6 dB point, and with only 61 coefficients (61 ms) the edge is wide, so it starts dropping early. Above 20 Hz the FIR actually falls faster (−40 dB at 44.8 Hz vs 62.6 Hz for the IIR).

### Spectra

![Amplitude spectra](figures/fig3.png)

All four tones fall exactly on a bin (df = Fs / N = 1000 / 2000 = 0.5 Hz), so the peak heights are their amplitudes. Expected output = input amplitude × filtfilt gain.

| | Clean | Noisy | FIR expected | FIR measured | IIR expected | IIR measured |
|---|---|---|---|---|---|---|
| 5 Hz | 1.00 | 0.999 | 0.93 | 0.930 | 1.00 | 0.999 |
| 12 Hz | 0.35 | 0.350 | 0.23 | 0.230 | 0.34 | 0.343 |
| 50 Hz | 0 | 0.346 | ≈ 0 | 0.0004 | ≈ 0 | 0.0014 |
| 137 Hz | 0 | 0.205 | ≈ 0 | 0.0001 | ≈ 0 | 0.0004 |

- **5 Hz:** kept by both.
- **12 Hz:** the IIR keeps 98 %, the FIR only 66 %. This is the main loss of useful signal. Measured and expected values match.
- **50 Hz and 137 Hz:** removed by both. The tiny peaks left are noise and edge effects, not the tones.

### RMSE

| Signal | RMSE (full 2 s) | RMSE (0.1–1.9 s) |
|---|---|---|
| Noisy input | 0.380 | 0.378 |
| FIR output | 0.106 | 0.106 |
| IIR output | 0.055 | 0.047 |

**What RMSE can tell:** one fair number for the average distance from the clean signal, so the filters can be ranked. The IIR error (0.055) is about half of the FIR error (0.106); the FIR reduces the error by 72 %, the IIR by 86 %.

**What RMSE cannot tell:** where the error comes from (the FIR error is mostly the lost 12 Hz, the IIR error is mostly leftover noise), whether it is a shape, height or timing error, or whether it comes from the edges. It also needs a clean reference, which a real sensor never has.

**Why the IIR RMSE is not 0:** the random noise inside 0–20 Hz passes through any low-pass. Its expected size is 0.25 × √(20/500) ≈ 0.05, which matches the IIR result.

### FIR vs IIR

**Edge effects:** The RMSE table shows them: leaving out the first and last 0.1 s lowers the IIR error from 0.055 to 0.047 (about 15 %). For the FIR the two values are the same (0.106), because its error is dominated by the steady 12 Hz loss everywhere. Near the ends `filtfilt` has to guess the signal outside the record, so start-up transients appear.

| | FIR (order 60) | IIR (Butterworth 4) |
|---|---|---|
| Coefficients | 61 | 10 |
| 12 Hz with filtfilt | −3.6 dB (loses signal) | −0.14 dB (flat) |
| Transition | starts early (−3 dB at 15.3 Hz) | sharp knee at 20 Hz |
| 50 / 137 Hz with filtfilt | −113 / −116 dB | −64 / −138 dB |
| Delay if run live | 30 ms, same for all frequencies | 21 ms at 5 Hz, 26 ms at 12 Hz |
| Stability | always stable | can become unstable (feedback) |

**Prefer FIR:** when the waveform shape must be kept in a live system (for example ECG), because every frequency is delayed by the same 30 ms. A longer FIR (order 200+) would also fix the 12 Hz loss.

**Prefer IIR:** on a small microcontroller or when latency matters: 10 coefficients give a flatter passband and a sharper knee than 61 FIR coefficients.

## Part B: Reduce a 50 Hz Hum in Audio

**Setup:** `load handel` gives Fs = 8192 Hz (8.92 s). Note: the assignment line `y(smile;` should be `y(:);`. A hum 0.15·sin(2π·50t) is added. Fs = 8192 > 102 Hz, and the stop-band edges [49 51] / 4096 = [0.0120 0.0125] are below 1.

**Filter:** `butter(2, [49 51]/(Fs/2), 'stop')`, applied with `filtfilt`.

### Waveform

![Audio waveform](figures/fig4.png)

**Observation:** The hum-added signal has a regular ripple every 20 ms (50 Hz). After filtering, the waveform lies on top of the clean one.

### Spectrum

![Audio spectrum](figures/fig5.png)

**Observation:** In the hum-added spectrum the hum is one sharp peak at 50 Hz (amplitude 0.15), clearest in the 45–55 Hz zoom. After filtering, the peak is gone and the filtered spectrum lies on the clean one, also at 50 Hz. Outside 48–52 Hz the filtered and clean spectra are the same.

### Listening

Played with `sound` at the same gain (0.8) for both signals, not `soundsc`, which rescales each signal on its own.

I could not hear a clear difference between the hum-added and the filtered audio. Likely reasons: my headphones/speakers reproduce 50 Hz only weakly, human hearing is much less sensitive at 50 Hz than at mid frequencies, and a pure 50 Hz sine has no harmonics (real mains hum also has 100, 150 Hz …, which makes it easier to hear). So the listening test is inconclusive here; the reduction is shown by the measurement instead (−68 dB at 50 Hz). The music itself sounded unchanged.

### 50 Hz attenuation

**Method:** single-frequency DFT, A = (2/N)·|Σ x[n]·e^(−j2π·50n/Fs)|, over 1–8 s. That is exactly 350 periods of 50 Hz (no leakage) and leaves out the first and last second, where `filtfilt` has start-up effects.

| Signal | 50 Hz amplitude | Change |
|---|---|---|
| Clean | 0.00031 | |
| Clean + hum | 0.150 | 0 dB |
| Band-stop 49–51 Hz | 0.000057 | −68.4 dB |
| Band-stop 45–55 Hz | 0.000011 | −82.6 dB |

From the filter response: −80 dB at 50 Hz single pass, about −160 dB with `filtfilt`, so the hum itself is removed completely. The small measured residual (0.000057) comes from the music's own content very close to 50 Hz, not from leftover hum. The wide filter removes more of that nearby music too, so its value is even lower.

### Narrow vs wide stop band

![Band-stop responses](figures/fig6.png)

| Gain with filtfilt | 45 Hz | 48 Hz | 50 Hz | 52 Hz | 55 Hz | 60 Hz |
|---|---|---|---|---|---|---|
| 49–51 Hz | 0 dB | −0.5 dB | −160 dB | −0.6 dB | 0 dB | 0 dB |
| 45–55 Hz | −6 dB | −36 dB | −104 dB | −29 dB | −6 dB | −0.7 dB |

**Trade-off:** The wide band-stop would still remove the hum if it drifted anywhere between about 46 and 54 Hz, and it settles faster. Its start-up error in the first second is half as large (RMS difference from clean 0.0077 vs 0.0151). But it also cuts real music between 45 and 55 Hz by 6–66 dB, which thins bass notes. Handel has little energy that low, so here the change is small: over 1–8 s the RMS difference from the clean audio is 0.0022 for the wide filter vs 0.0014 for the narrow one (the hum alone was 0.106). On music with strong bass it would be audible.

## Report Questions

**1. Why a 20 Hz low-pass?** The wanted parts are at 5 and 12 Hz and the nearest interference is at 50 Hz, so 20 Hz sits in the gap. It assumes the wanted sensor signal has nothing above 20 Hz; a fast event (sharp step or spike) would be smoothed away.

**2. Which filter is better?** The IIR, for "remove interference, keep both wanted parts". Evidence: RMSE 0.055 vs 0.106, the spectrum keeps 12 Hz at 0.343 vs 0.230, and the response is −0.14 dB vs −3.6 dB at 12 Hz while both remove 50 Hz by more than 60 dB. The FIR is simply too short for a 20 Hz cutoff at Fs = 1000 Hz.

**3. Live, low latency?** `filtfilt` needs the whole recording and runs backwards, so it cannot run live. Use a causal filter (`filter`, sample by sample). Then the delay comes back (FIR 30 ms, IIR about 21–26 ms) and the attenuation is halved in dB. I would use the IIR, as second-order sections for numerical safety, because it has the shortest delay and the least computation.

**4. Why a narrow band-stop for hum? What if it drifts?** A steady hum is one frequency, so a narrow notch removes it and leaves everything else almost untouched. If it drifts, widen the notch a little (losing some nearby sound), or better, use an adaptive notch that tracks the hum frequency. Harmonics (100, 150 Hz …) need more notches.

**5. Limitation and improvement:** The interference here is synthetic and perfectly steady, and the clean signal is known, so RMSE can be computed. A real system has no clean reference, drifting hum and non-white noise. Improvement: an analogue anti-aliasing filter before the ADC, reduce hum at the source (shielding, grounding), and judge filters with measurable values such as the residual 50 Hz level.

## AI Usage

I used Claude (AI assistant) to help write the MATLAB script and draft the explanations. I ran the script myself in MATLAB, checked the plots and the printed values (gains, spectrum amplitudes, RMSE, 50 Hz attenuation), and did the listening test myself.
