# Lecture 07: Audio Signal Processing and AI for Audio

**Selected option:** Option C: Analyse an environmental sound

**Audio file:** `data/1-100032-A-0.wav` (ESC-50, class *dog*, 5 s, mono, 44.1 kHz)

**Settings:** resampled to 16 kHz, Hann window, spectrogram windows of 512 and 2048 samples, 160-sample hop (10 ms) for both.

---

## Task 1: Listen, waveform and spectrum

**Listening:** One short, sharp, fairly high-pitched bark (more "yap" than "woof") in the middle of the clip. Before and after it there is complete silence.

![Waveform and spectrum](results/01_waveform_spectrum.png)

**Waveform:** There is only one event, at about 2.25–2.5 s, with a peak amplitude of 0.98. 91.9 % of the samples are exactly zero, because ESC-50 pads short events with digital silence.

**Spectrum:** 90 % of the energy is between 0.8 and 2.4 kHz, and the highest peak is at 852 Hz. There is almost nothing below 500 Hz (0.0 %), and above 4 kHz the level is 30–60 dB below the peak (0.2 % of the energy).

| Band | Share of energy |
|---|---|
| 0–500 Hz | 0.0 % |
| 500–1000 Hz | 27.9 % |
| 1000–2000 Hz | 50.9 % |
| 2000–4000 Hz | 21.0 % |
| 4000–8000 Hz | 0.2 % |

## Task 2: Spectrograms with 512 and 2048 samples

![Spectrograms 512 vs 2048](results/02_spectrograms_512_vs_2048.png)

![Zoom on the bark](results/03_bark_zoom_512_vs_2048.png)

Both panels use the same hop (160 samples = 10 ms) and the same dB colour scale.

## Task 3: Time interval and frequency region

- **Time interval:** **2.27–2.43 s** (about 160 ms, from the 512-sample window). This is the bark. A weak tail fades out by about 2.55 s.
- **Frequency region:** **0.8–2.4 kHz**. Inside it there are three bright bands: about 0.8–1.0 kHz (strongest, peak 852 Hz), 1.6–1.7 kHz and 2.2–2.3 kHz. The bark is noisy rather than a clean tone, so these show up as broad bands rather than thin harmonic lines.

## Task 4: Effect of window length

| | 512 samples | 2048 samples |
|---|---|---|
| Window length | 32 ms | 128 ms |
| Bin spacing | 31.25 Hz | 7.81 Hz |
| Bark start – end (−20 dB, 600–2500 Hz) | 2.27 – 2.43 s | 2.24 – 2.45 s |
| Measured bark duration | 160 ms | 210 ms |
| Strongest bin | 812.5 Hz at 2.29 s | 851.6 Hz at 2.33 s |

- **512 samples:** better time resolution. The bark has sharp start and end edges, and the 160 ms duration matches the waveform. But the 31 Hz bins only locate the peak to within about 31 Hz, so the bands look blocky.
- **2048 samples:** better frequency resolution. With 7.8 Hz bins the peak lands at 851.6 Hz, matching the 852 Hz from the whole-clip spectrum. But each frame is 128 ms long, most of the bark, so the bark is smeared in time. Energy shows up about 30 ms before the real start, and the measured duration grows to 210 ms.
- The hop sets how often frames are taken (every 10 ms in both). The resolution is set by the window length: Δt ≈ N/fs and Δf = fs/N, so improving one makes the other worse.

## Main conclusion

The clip contains one dog bark at 2.27–2.43 s with its energy in 0.8–2.4 kHz (peak 852 Hz). The 512-sample window is better for finding *when* the bark happens. The 2048-sample window is better for measuring its *frequencies*, but it stretches the bark from 160 ms to 210 ms.

## Limitation

This is one 5 s clip with a single bark, padded with digital silence. So the interval and frequency region describe this one bark from this one dog, not barks in general. There is also no real background noise, so the analysis does not show how easy the bark would be to find in a noisy recording. The −20 dB threshold and the 600–2500 Hz band used to measure the duration are my own choices, and other values would move the start and end times slightly.

## AI Usage

I used Claude Code (AI assistant) to help write the notebook and draft the explanations. I ran the notebook, listened to the clip, checked the plots and compared the measured values (bark timing, peak frequency, bin spacing) with the figures.
