%% Lab 7: Traditional Filters vs AI Filter (DnCNN) for Gaussian noise
% Compares mean, median, Gaussian blur and adaptive Wiener filters with the
% pre-trained DnCNN denoising network, using MSE, PSNR, SSIM and run time.
close all; clear; clc;
rng(0);   % same noise on every run

scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir), scriptDir = pwd; end
figDir = fullfile(scriptDir, 'figures');
if ~exist(figDir, 'dir'), mkdir(figDir); end
saveFig = @(name) exportgraphics(gcf, fullfile(figDir, [name '.png']), 'Resolution', 150);

%% 1. Setup: load an image and add Gaussian noise
originalImage = im2double(imread('cameraman.tif'));
noiseSigma = 0.04;
noisyImage = imnoise(originalImage, 'gaussian', 0, noiseSigma^2);

%% 2. Traditional filters
tic; meanFiltered   = imfilter(noisyImage, fspecial('average', 3), 'replicate'); tMean = toc;
tic; medianFiltered = medfilt2(noisyImage, [3 3], 'symmetric');                 tMed  = toc;
tic; gaussFiltered  = imgaussfilt(noisyImage, 0.8);                             tGau  = toc;
% Adaptive Wiener: smooths less where the local variance is high (edges)
tic; traditionalFiltered = wiener2(noisyImage, [5 5], noiseSigma^2);            tWie  = toc;

%% 3. AI filter: pre-trained DnCNN
net = denoisingNetwork('DnCNN');
denoiseImage(noisyImage, net);                       % warm-up (first call loads the network)
tic; aiFiltered = denoiseImage(noisyImage, net); tAI = toc;

figure('Position', [100 100 1400 330]);
subplot(1, 4, 1); imshow(originalImage); title('Original Image');
subplot(1, 4, 2); imshow(noisyImage); title(sprintf('Noisy (\\sigma = %.2f)', noiseSigma));
subplot(1, 4, 3); imshow(traditionalFiltered); title('Traditional (Wiener) Filter');
subplot(1, 4, 4); imshow(aiFiltered); title('AI (DnCNN) Filter');
saveFig('1_wiener_vs_dncnn');

figure('Position', [100 100 1400 330]);
subplot(1, 4, 1); imshow(meanFiltered);   title('Mean 3x3');
subplot(1, 4, 2); imshow(medianFiltered); title('Median 3x3');
subplot(1, 4, 3); imshow(gaussFiltered);  title('Gaussian blur \sigma=0.8');
subplot(1, 4, 4); imshow(traditionalFiltered); title('Wiener 5x5');
saveFig('2_traditional_filters');

% Zoom on the camera and coat (fine detail) + what each filter removed
r = 40:140; c = 90:190;
figure('Position', [100 100 1400 620]);
imgs = {originalImage, noisyImage, medianFiltered, traditionalFiltered, aiFiltered};
names = {'Original', 'Noisy', 'Median', 'Wiener', 'DnCNN'};
for k = 1:5
    subplot(2, 5, k); imshow(imgs{k}(r, c)); title(['Zoom: ' names{k}]);
end
removed = {[], [], noisyImage - medianFiltered, noisyImage - traditionalFiltered, noisyImage - aiFiltered};
for k = 3:5
    subplot(2, 5, 5 + k); imshow(removed{k} + 0.5); title(['Removed by ' names{k}]);
end
saveFig('3_zoom_and_removed');

%% 4. Quantitative evaluation (MSE, PSNR, SSIM, run time)
methods = {'Noisy image', 'Mean 3x3', 'Median 3x3', 'Gaussian blur', 'Wiener 5x5', 'AI (DnCNN)'};
outs    = {noisyImage, meanFiltered, medianFiltered, gaussFiltered, traditionalFiltered, aiFiltered};
times   = [0, tMean, tMed, tGau, tWie, tAI];
fprintf('\n--- Image Quality Metrics Comparison (sigma = %.2f) ---\n', noiseSigma);
fprintf('%-14s | %8s | %9s | %6s | %9s\n', 'Method', 'MSE', 'PSNR (dB)', 'SSIM', 'Time (ms)');
for k = 1:numel(methods)
    fprintf('%-14s | %8.5f | %9.2f | %6.3f | %9.1f\n', methods{k}, immse(outs{k}, originalImage), ...
        psnr(outs{k}, originalImage), ssim(outs{k}, originalImage), 1000*times(k));
end

%% 5. Noise-level sweep: how do Wiener and DnCNN behave as noise grows?
sigmas = [0.02 0.04 0.08 0.12 0.20];
P = zeros(numel(sigmas), 3); S = P;
for k = 1:numel(sigmas)
    s = sigmas(k);
    n = imnoise(originalImage, 'gaussian', 0, s^2);
    w = wiener2(n, [5 5], s^2);
    a = denoiseImage(n, net);
    P(k, :) = [psnr(n, originalImage), psnr(w, originalImage), psnr(a, originalImage)];
    S(k, :) = [ssim(n, originalImage), ssim(w, originalImage), ssim(a, originalImage)];
end
fprintf('\n--- Noise sweep: PSNR (dB) / SSIM ---\n');
fprintf('sigma | Noisy          | Wiener         | DnCNN\n');
for k = 1:numel(sigmas)
    fprintf('%.2f  | %5.2f / %.3f | %5.2f / %.3f | %5.2f / %.3f\n', sigmas(k), P(k,1), S(k,1), P(k,2), S(k,2), P(k,3), S(k,3));
end
figure('Position', [100 100 1000 380]);
subplot(1, 2, 1); plot(sigmas, P, '-o', 'LineWidth', 1.5); grid on;
xlabel('Noise \sigma'); ylabel('PSNR (dB)'); legend('Noisy', 'Wiener', 'DnCNN'); title('PSNR vs noise level');
subplot(1, 2, 2); plot(sigmas, S, '-o', 'LineWidth', 1.5); grid on;
xlabel('Noise \sigma'); ylabel('SSIM'); legend('Noisy', 'Wiener', 'DnCNN'); title('SSIM vs noise level');
saveFig('4_noise_sweep');

fprintf('Figures saved to %s\n', figDir);
