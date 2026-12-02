% Exercise 2: Find two frequencies with the FFT
fs = 200;
T = 1;
t = 0:1/fs:T-1/fs;
x = 0.8*sin(2*pi*15*t) + 0.4*sin(2*pi*40*t);

N = length(x);
Y = fft(x);
P2 = abs(Y/N);
P1 = P2(1:N/2+1);
P1(2:end-1) = 2*P1(2:end-1);
f = fs*(0:N/2)/N;

figure
subplot(2, 1, 1)
plot(t, x)
grid on
xlabel('Time (s)')
ylabel('Amplitude')
title('Time domain')

subplot(2, 1, 2)
plot(f, P1)
grid on
xlabel('Frequency (Hz)')
ylabel('Amplitude')
title('Single-sided amplitude spectrum')
saveas(gcf, 'two-frequency-spectrum.png')

[pk, idx] = maxk(P1, 2);
fprintf('Peak at %.1f Hz, amplitude %.3f\n', [f(idx); pk]);
fprintf('N = %d, bin spacing = %.2f Hz\n', N, fs/N);
