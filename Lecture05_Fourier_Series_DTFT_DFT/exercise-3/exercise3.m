% Exercise 3: Spectral leakage
fs = 200;
d = 4;                      % last digit of student number
f2 = 13.2 + 0.17*d;

figure
% 1 s and 4 s recordings
for i = 1:2
    T = [1 4];
    t = 0:1/fs:T(i)-1/fs;
    x = 0.8*sin(2*pi*15*t) + 0.4*sin(2*pi*f2*t);
    [f, P1] = spectrum(x, fs, length(x));
    subplot(3, 1, i)
    stem(f, P1, '.')
    grid on
    xlim([0 30])
    xlabel('Frequency (Hz)')
    ylabel('Amplitude')
    title(sprintf('T = %d s, bin spacing = %.2f Hz', T(i), fs/length(x)))
end

% 1 s recording, zero-padded to 4N
t = 0:1/fs:1-1/fs;
x = 0.8*sin(2*pi*15*t) + 0.4*sin(2*pi*f2*t);
[f, P1] = spectrum(x, fs, 4*length(x));
subplot(3, 1, 3)
stem(f, P1, '.')
grid on
xlim([0 30])
xlabel('Frequency (Hz)')
ylabel('Amplitude')
title('T = 1 s, zero-padded to 4N, point spacing = 0.25 Hz')

sgtitle(sprintf('d = %d, f2 = %.2f Hz', d, f2))
saveas(gcf, 'leakage-comparison.png')

function [f, P1] = spectrum(x, fs, Nfft)
    % Single-sided amplitude spectrum (scaled by the real signal length)
    Y = fft(x, Nfft);
    P2 = abs(Y / length(x));
    P1 = P2(1:Nfft/2+1);
    P1(2:end-1) = 2*P1(2:end-1);
    f = fs*(0:Nfft/2)/Nfft;
end
