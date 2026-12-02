%% Digital Filtering Assignment - Part A (sensor) and Part B (50 Hz audio hum)
% Run in MATLAB (R2022a or newer) with Signal Processing Toolbox.
% Produces figures 1-6 and prints every number used in the report
% to the Command Window.

clear; close all; clc;
fprintf('MATLAB version: %s\n', version);
sp = ver('signal');
if ~isempty(sp), fprintf('Signal Processing Toolbox: %s %s\n\n', sp(1).Version, sp(1).Release); end

% Helper: magnitude response in dB at chosen frequencies (single pass)
gainDb = @(b, a, f, Fs) 20*log10(abs(polyval(b, exp(1j*2*pi*f/Fs))) ./ ...
                                 abs(polyval(a, exp(1j*2*pi*f/Fs))));

%% ===================== PART A: sensor signal ===========================
Fs = 1000;                                   % sample rate [Hz]
t  = (0:1/Fs:2-1/Fs)';                       % 2 s, 2000 samples
rng(7);                                      % reproducible noise
clean = sin(2*pi*5*t) + 0.35*sin(2*pi*12*t);                         % wanted
noise = 0.35*sin(2*pi*50*t) + 0.20*sin(2*pi*137*t) + 0.25*randn(size(t));
x     = clean + noise;                       % measured signal

% Filter design: low-pass, 20 Hz cutoff
fc = 20;
Wn = fc/(Fs/2);                              % normalized cutoff (1 = Nyquist)
bFIR = fir1(60, Wn, 'low');                  % FIR, order 60 (61 taps)
[bIIR, aIIR] = butter(4, Wn, 'low');         % IIR, 4th-order Butterworth

% Zero-phase filtering (offline): forward + backward pass
yFIR = filtfilt(bFIR, 1,    x);
yIIR = filtfilt(bIIR, aIIR, x);

%% Figure 1: time domain, 0.2 s section, same axes
idx = t >= 1.0 & t < 1.2;
figure(1);
plot(t(idx), x(idx), 'Color', [0.65 0.65 0.65]); hold on;
plot(t(idx), clean(idx), 'k', 'LineWidth', 2);
plot(t(idx), yFIR(idx), 'b--', 'LineWidth', 1.5);
plot(t(idx), yIIR(idx), 'r-.', 'LineWidth', 1.5);
grid on; xlim([1 1.2]);
xlabel('Time (s)'); ylabel('Amplitude (a.u.)');
title('Part A: clean, noisy, FIR and IIR outputs (1.0-1.2 s)');
legend('Noisy input', 'Clean reference', 'FIR output (order 60)', ...
       'IIR output (Butterworth 4)', 'Location', 'best');

%% Figure 2: magnitude responses (freqz), 20 Hz cutoff marked
[hF, f] = freqz(bFIR, 1,    8192, Fs);
[hI, ~] = freqz(bIIR, aIIR, 8192, Fs);
magF = 20*log10(abs(hF) + eps);
magI = 20*log10(abs(hI) + eps);
figure(2);
plot(f, magF, 'b', 'LineWidth', 1.5); hold on;
plot(f, magI, 'r', 'LineWidth', 1.5);
plot(f, 2*magF, 'b:', 'LineWidth', 1.2);     % effective response with filtfilt
plot(f, 2*magI, 'r:', 'LineWidth', 1.2);
xline(fc, 'k--', '20 Hz cutoff', 'LineWidth', 1.2);
xline([5 12 50 137], ':', 'HandleVisibility', 'off');
yline(-3, ':', '-3 dB', 'HandleVisibility', 'off');
grid on; xlim([0 200]); ylim([-140 5]);
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
title('Part A: magnitude responses (solid = single pass, dotted = filtfilt)');
legend('FIR order 60', 'Butterworth order 4', 'FIR with filtfilt', ...
       'Butterworth with filtfilt', '20 Hz cutoff', 'Location', 'southwest');

fKey = [5 12 20 50 137];
gF = gainDb(bFIR, 1,    fKey, Fs);
gI = gainDb(bIIR, aIIR, fKey, Fs);
fprintf('=== Part A: gain at key frequencies (dB) ===\n');
fprintf('%8s %12s %12s %16s %16s\n', 'f (Hz)', 'FIR 1-pass', 'IIR 1-pass', 'FIR filtfilt', 'IIR filtfilt');
fprintf('%8g %12.2f %12.2f %16.2f %16.2f\n', [fKey; gF; gI; 2*gF; 2*gI]);
fprintf('FIR -3 dB at %.1f Hz, -40 dB at %.1f Hz\n', f(find(magF < -3, 1)), f(find(magF < -40, 1)));
fprintf('IIR -3 dB at %.1f Hz, -40 dB at %.1f Hz\n', f(find(magI < -3, 1)), f(find(magI < -40, 1)));
fprintf('Coefficients: FIR %d, IIR %d (b) + %d (a)\n', numel(bFIR), numel(bIIR), numel(aIIR));
[gd, fgd] = grpdelay(bIIR, aIIR, 8192, Fs);
fprintf('Causal delay: FIR %.1f ms (constant), IIR %.1f ms at 5 Hz, %.1f ms at 12 Hz\n\n', ...
        (numel(bFIR)-1)/2/Fs*1000, interp1(fgd, gd, 5)/Fs*1000, interp1(fgd, gd, 12)/Fs*1000);

%% Figure 3: single-sided amplitude spectra + RMSE
N  = numel(x);
fA = (0:N/2)' * Fs/N;                        % 0.5 Hz bin spacing
S  = abs(fft([x yFIR yIIR clean]))/N;        % fft works column by column
S  = S(1:N/2+1, :);
S(2:end-1, :) = 2*S(2:end-1, :);             % single-sided amplitude

figure(3);
semilogy(fA, S(:,1), 'Color', [0.65 0.65 0.65]); hold on;
semilogy(fA, S(:,2), 'b', 'LineWidth', 1.2);
semilogy(fA, S(:,3), 'r', 'LineWidth', 1.2);
xline(fc, 'k--', '20 Hz cutoff'); xline([5 12 50 137], ':');
grid on; xlim([0 200]); ylim([1e-5 2]);
xlabel('Frequency (Hz)'); ylabel('Amplitude (a.u., log scale)');
title('Part A: single-sided amplitude spectra');
legend('Noisy input', 'FIR output', 'IIR output', 'Location', 'northeast');

k = round([5 12 50 137]/(Fs/N)) + 1;
fprintf('=== Part A: spectrum amplitude at 5, 12, 50, 137 Hz ===\n');
fprintf('%8s %8s %8s %8s %8s\n', 'f (Hz)', 'clean', 'noisy', 'FIR', 'IIR');
fprintf('%8g %8.4f %8.4f %8.4f %8.4f\n', [[5 12 50 137]; S(k,4)'; S(k,1)'; S(k,2)'; S(k,3)']);

rmse = @(y, m) sqrt(mean((y(m) - clean(m)).^2));
whole = true(size(t));
mid   = t >= 0.1 & t < 1.9;                  % without the first/last 0.1 s
Signal      = {'Noisy input'; 'FIR output'; 'IIR output'};
RMSE_full   = [rmse(x, whole); rmse(yFIR, whole); rmse(yIIR, whole)];
RMSE_middle = [rmse(x, mid);   rmse(yFIR, mid);   rmse(yIIR, mid)];
fprintf('\n=== Part A: RMSE against clean signal ===\n');
disp(table(Signal, RMSE_full, RMSE_middle));

%% ===================== PART B: 50 Hz hum in audio ======================
audio   = load('handel');                    % y and Fs
FsAudio = audio.Fs;
xClean  = audio.y(:);                        % column vector
tAudio  = (0:numel(xClean)-1)'/FsAudio;
assert(FsAudio > 102, 'Fs must exceed 102 Hz to represent 50 Hz.');
xHum = xClean + 0.15*sin(2*pi*50*tAudio);    % add a known hum

[bN, aN] = butter(2, [49 51]/(FsAudio/2), 'stop');   % narrow band-stop
yAudio   = filtfilt(bN, aN, xHum);
[bW, aW] = butter(2, [45 55]/(FsAudio/2), 'stop');   % wide band-stop
yWide    = filtfilt(bW, aW, xHum);
fprintf('\n=== Part B ===\nHandel: Fs = %d Hz, %.2f s\n', FsAudio, numel(xClean)/FsAudio);

%% Figure 4: waveform before and after (same axes)
idx = tAudio >= 3.0 & tAudio < 3.1;
yl  = 1.1*max(abs(xHum(idx)));
figure(4);
subplot(3,1,1); plot(tAudio(idx), xClean(idx), 'k'); grid on; ylim([-yl yl]);
ylabel('Amplitude'); title('Clean');
subplot(3,1,2); plot(tAudio(idx), xHum(idx), 'Color', [0.4 0.4 0.4]); grid on; ylim([-yl yl]);
ylabel('Amplitude'); title('Clean + 50 Hz hum');
subplot(3,1,3); plot(tAudio(idx), yAudio(idx), 'r'); hold on;
plot(tAudio(idx), xClean(idx), 'k:'); grid on; ylim([-yl yl]);
ylabel('Amplitude'); title('After 49-51 Hz band-stop'); legend('Filtered', 'Clean');
xlabel('Time (s)');

%% Figure 5: spectrum 0-200 Hz (segment 1-8 s = exactly 350 periods of 50 Hz)
seg = tAudio >= 1 & tAudio < 8;
M   = nnz(seg);
fB  = (0:M/2)' * FsAudio/M;
B   = abs(fft([xClean(seg) xHum(seg) yAudio(seg) yWide(seg)]))/M;
B   = B(1:M/2+1, :);
B(2:end-1, :) = 2*B(2:end-1, :);
figure(5);
for n = 1:2                                   % left: 0-200 Hz, right: zoom on 45-55 Hz
    subplot(1,2,n);
    semilogy(fB, B(:,2), 'Color', [0.6 0.6 0.6], 'LineWidth', 1.2); hold on;
    semilogy(fB, B(:,1), 'k');
    semilogy(fB, B(:,3), 'r', 'LineWidth', 1.2);
    xline(50, 'r--', '50 Hz');
    grid on; ylim([1e-6 1]);
    xlabel('Frequency (Hz)'); ylabel('Amplitude (log scale)');
    if n == 1, xlim([0 200]); title('Part B: spectrum 0-200 Hz');
    else,      xlim([45 55]); title('Zoom 45-55 Hz'); end
end
legend('Clean + hum', 'Clean', 'Filtered 49-51 Hz', 'Location', 'northeast');

%% 50 Hz amplitude: single-frequency DFT over 1-8 s
a50 = @(s) 2*abs(sum(s .* exp(-1j*2*pi*50*(0:numel(s)-1)'/FsAudio)))/numel(s);
A50 = [a50(xClean(seg)); a50(xHum(seg)); a50(yAudio(seg)); a50(yWide(seg))];
fprintf('=== Part B: 50 Hz amplitude (1-8 s) ===\n');
fprintf('Clean            : %.6f\n', A50(1));
fprintf('Clean + hum      : %.6f\n', A50(2));
fprintf('Filtered 49-51 Hz: %.6f  (%.1f dB)\n', A50(3), 20*log10(A50(3)/A50(2)));
fprintf('Filtered 45-55 Hz: %.6f  (%.1f dB)\n', A50(4), 20*log10(A50(4)/A50(2)));
fprintf('freqz at 50 Hz: narrow %.1f dB (filtfilt %.1f), wide %.1f dB (filtfilt %.1f)\n', ...
        gainDb(bN, aN, 50, FsAudio), 2*gainDb(bN, aN, 50, FsAudio), ...
        gainDb(bW, aW, 50, FsAudio), 2*gainDb(bW, aW, 50, FsAudio));
fprintf('RMS difference from clean (1-8 s): hum %.5f, narrow %.5f, wide %.5f\n', ...
        rms(xHum(seg)-xClean(seg)), rms(yAudio(seg)-xClean(seg)), rms(yWide(seg)-xClean(seg)));
first = tAudio < 1;
fprintf('RMS difference from clean (first 1 s): narrow %.5f, wide %.5f\n', ...
        rms(yAudio(first)-xClean(first)), rms(yWide(first)-xClean(first)));
fNear = [45 48 49 51 52 55 60];
fprintf('filtfilt gain (dB) at %s Hz\n  narrow: %s\n  wide:   %s\n', mat2str(fNear), ...
        mat2str(round(20*gainDb(bN, aN, fNear, FsAudio))/10), ...
        mat2str(round(20*gainDb(bW, aW, fNear, FsAudio))/10));

%% Figure 6: band-stop responses, narrow vs wide
[hN, fN] = freqz(bN, aN, 2^16, FsAudio);
[hW, ~ ] = freqz(bW, aW, 2^16, FsAudio);
figure(6);
plot(fN, 20*log10(abs(hN)+eps), 'r', 'LineWidth', 1.5); hold on;
plot(fN, 20*log10(abs(hW)+eps), 'b', 'LineWidth', 1.5);
xline(50, 'k--', '50 Hz'); yline(-3, ':', '-3 dB');
grid on; xlim([30 70]); ylim([-90 5]);
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB, single pass)');
title('Part B: band-stop responses, 49-51 Hz vs 45-55 Hz');
legend('49-51 Hz', '45-55 Hz', 'Location', 'southwest');

%% Listening test (run these lines by hand, with headphones)
% sound(0.8*xHum,   FsAudio); pause(numel(xHum)/FsAudio + 1);
% sound(0.8*yAudio, FsAudio); pause(numel(yAudio)/FsAudio + 1);
% sound(0.8*yWide,  FsAudio);
