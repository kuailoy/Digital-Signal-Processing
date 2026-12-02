% Exercise 1: Build a square wave from odd harmonics
t = linspace(-1, 1, 4000);
Hs = [1 3 9 25];

figure
for i = 1:4
    H = Hs(i);
    x = zeros(size(t));
    for k = 1:2:H
        x = x + (4/pi) * sin(2*pi*k*t) / k;
    end
    subplot(2, 2, i)
    plot(t, x)
    grid on
    ylim([-1.4 1.4])
    xlabel('Time (s)')
    ylabel('Amplitude')
    title(sprintf('H = %d', H))
    fprintf('H = %d, max = %.3f\n', H, max(x));
end
sgtitle('Square wave approximation')
saveas(gcf, 'square-wave-comparison.png')
