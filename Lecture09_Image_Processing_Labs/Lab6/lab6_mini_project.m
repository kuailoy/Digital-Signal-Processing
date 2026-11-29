%% Lab 6: Mini Project – Reading a Page under Uneven Light
% Problem: a printed page photographed with strong uneven lighting. A single
% global threshold cannot separate text from paper, because the paper in the
% dark corner is darker than the text in the bright area.
% Pipeline: denoise -> estimate illumination (low-pass) -> remove it ->
% enhance contrast -> threshold (Otsu) -> edges / frequency check.
close all; clear; clc;

scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir), scriptDir = pwd; end
figDir = fullfile(scriptDir, 'figures');
if ~exist(figDir, 'dir'), mkdir(figDir); end
saveFig = @(name) exportgraphics(gcf, fullfile(figDir, [name '.png']), 'Resolution', 150);

% 1) Load the image (MATLAB demo image: page under uneven light)
I = im2double(imread('printedtext.png'));
if size(I,3) == 3, I = rgb2gray(I); end

% Baseline: global Otsu on the raw image
BW_raw = imbinarize(I, graythresh(I));

% 2) Pre-process: noise removal (median, keeps text edges)
I_filt = medfilt2(I,[3 3]);

% 3) Estimate the illumination: a very strong low-pass keeps only the slow
%    brightness change across the page and removes the text (high frequency)
illum = imgaussfilt(I_filt, 30);

% 4) Remove the illumination: divide (light is multiplicative: image = light x paper)
I_flat = I_filt ./ max(illum, eps);
I_flat = mat2gray(I_flat);

% 5) Enhance contrast
I_enh = imadjust(I_flat, stretchlim(I_flat, [0.01 0.99]), [0 1]);

% 6) Threshold the corrected image (global Otsu now works)
BW = imbinarize(I_enh, graythresh(I_enh));

% 7) Extract features: edges of the characters
edges = edge(I_enh,'Canny',[0.1 0.25]);

% 8) Frequency view: the illumination lives at the centre (low frequencies)
F  = fftshift(fft2(I));
Ff = fftshift(fft2(I_enh));

% 9) Visualization
figure; montage({I, illum, I_flat, I_enh},'Size',[1 4]);
title('Original | Estimated illumination (LP) | Divided | Enhanced');
saveFig('1_illumination_correction');

figure; montage({BW_raw, BW},'Size',[1 2]);
title('Global Otsu on original | Otsu after illumination correction');
saveFig('2_threshold_before_after');

r = 300:550; c = 50:550;      % zoom on the dark (left) region
figure; montage({I(r,c), BW_raw(r,c), BW(r,c), edges(r,c)},'Size',[2 2]);
title('Zoom (dark area): original | raw Otsu | corrected Otsu | Canny edges');
saveFig('3_zoom_dark_area');

figure('Position', [100 100 1000 350]);
subplot(1,2,1); imshow(log(1+abs(F)),[]);  title('Spectrum: original');
subplot(1,2,2); imshow(log(1+abs(Ff)),[]); title('Spectrum: corrected');
saveFig('4_spectrum');

fprintf('Illumination range (LP estimate): %.2f to %.2f\n', min(illum(:)), max(illum(:)));
fprintf('Ink pixels: raw Otsu %.1f%% | corrected Otsu %.1f%%\n', 100*mean(~BW_raw(:)), 100*mean(~BW(:)));
fprintf('Figures saved to %s\n', figDir);
