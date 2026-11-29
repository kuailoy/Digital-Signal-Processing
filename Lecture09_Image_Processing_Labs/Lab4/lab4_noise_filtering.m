%% Lab 4: Noise and Filtering
% Model common noise types (Gaussian, salt-and-pepper), measure MSE and SNR,
% and compare mean, median and Gaussian filters for noise reduction.
close all; clear; clc;
rng(0);   % same noise on every run

scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir), scriptDir = pwd; end
figDir = fullfile(scriptDir, 'figures');
if ~exist(figDir, 'dir'), mkdir(figDir); end
saveFig = @(name) exportgraphics(gcf, fullfile(figDir, [name '.png']), 'Resolution', 150);

% SNR in dB: signal power over error power
snr_db = @(X, ref) 10*log10(sum(ref(:).^2) / sum((X(:) - ref(:)).^2));

I = im2double(rgb2gray(imread('peppers.png')));

%% 1) Add different noise types
I_gauss = imnoise(I,'gaussian',0,0.01);
I_sp = imnoise(I,'salt & pepper',0.05);
figure; montage({I, I_gauss, I_sp},'Size',[1 3]);
title('Original | Gaussian noise | Salt & pepper noise');
saveFig('1_noise_types');

%% 2) Compute simple quality metrics
MSE_gauss = immse(I_gauss, I);
MSE_sp = immse(I_sp, I);
fprintf('Noisy      MSE Gaussian: %.4f (SNR %.1f dB) | MSE S&P: %.4f (SNR %.1f dB)\n', ...
    MSE_gauss, snr_db(I_gauss, I), MSE_sp, snr_db(I_sp, I));

%% 3) Linear filtering (mean, Gaussian)
h_avg = fspecial('average',3);
I_avg_gauss = imfilter(I_gauss,h_avg,'replicate');
I_avg_sp = imfilter(I_sp,h_avg,'replicate');
h_gauss = fspecial('gaussian',[3 3],0.7);
I_gauss_gauss = imfilter(I_gauss,h_gauss,'replicate');
I_gauss_sp = imfilter(I_sp,h_gauss,'replicate');

%% 4) Non-linear filtering (median)
I_med_gauss = medfilt2(I_gauss,[3 3]);
I_med_sp = medfilt2(I_sp,[3 3]);
figure; montage({I_avg_sp, I_med_sp, I_avg_gauss, I_med_gauss},'Size',[2 2]);
title('Top: Avg vs Median (S&P) | Bottom: Avg vs Median (Gaussian)');
saveFig('4_avg_vs_median');

% Zoom on a detail to compare edge sharpness
r = 150:250; c = 200:330;
figure; montage({I(r,c), I_avg_sp(r,c), I_med_sp(r,c), I_gauss_gauss(r,c)},'Size',[1 4]);
title('Zoom: original | avg (S&P) | median (S&P) | Gaussian (Gaussian noise)');
saveFig('4b_zoom');

%% 5) Compare metrics after filtering
fprintf('S&P noise  -> avg: MSE %.4f (SNR %.1f dB) | Gaussian: MSE %.4f (SNR %.1f dB) | median: MSE %.4f (SNR %.1f dB)\n', ...
    immse(I_avg_sp,I), snr_db(I_avg_sp,I), immse(I_gauss_sp,I), snr_db(I_gauss_sp,I), immse(I_med_sp,I), snr_db(I_med_sp,I));
fprintf('Gauss noise-> avg: MSE %.4f (SNR %.1f dB) | Gaussian: MSE %.4f (SNR %.1f dB) | median: MSE %.4f (SNR %.1f dB)\n', ...
    immse(I_avg_gauss,I), snr_db(I_avg_gauss,I), immse(I_gauss_gauss,I), snr_db(I_gauss_gauss,I), immse(I_med_gauss,I), snr_db(I_med_gauss,I));

fprintf('Figures saved to %s\n', figDir);
