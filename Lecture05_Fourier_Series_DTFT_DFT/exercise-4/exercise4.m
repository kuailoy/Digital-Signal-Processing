% Exercise 4: Compare the DTFT and DFT
x = [1 1 1 1];
n = 0:length(x)-1;

% DTFT at 1000 frequencies between -pi and pi
w = linspace(-pi, pi, 1000);
X = x * exp(-1j * (n.' * w));

% DFT with 4 and 64 points, frequencies k*2*pi/N shifted to [-pi, pi)
X4  = fftshift(fft(x, 4));
X64 = fftshift(fft(x, 64));
w4  = (-2:1) * 2*pi/4;
w64 = (-32:31) * 2*pi/64;

figure
plot(w, abs(X), 'k')
hold on
stem(w64, abs(X64), 'b.')
stem(w4, abs(X4), 'r', 'filled', 'LineWidth', 1.5)
hold off
grid on
xlim([-pi pi])
xlabel('Angular frequency (rad/sample)')
ylabel('Magnitude')
title('DTFT and DFT of x = [1 1 1 1]')
legend('DTFT', 'fft(x,64)', 'fft(x,4)')
saveas(gcf, 'dtft-dft-comparison.png')

disp('fft(x,4) ='); disp(fft(x, 4))
