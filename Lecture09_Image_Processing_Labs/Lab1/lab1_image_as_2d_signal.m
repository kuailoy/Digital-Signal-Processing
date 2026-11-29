%% Lab 1: Image as a 2D Signal (Sampling, Quantization, Histograms, Enhancement)
%
% -------------------------------------------------------------------------
% Quick Notes:
% - If 'peppers.png' is not available, use 'cameraman.tif' or any local image.
% - Emphasize mapping: quantization->bit-depth; dynamic range->contrast; sampling->resize.
% - Gamma is nonlinear; contrast stretching is linear remapping.
% -------------------------------------------------------------------------
close all; clear; clc;

% Save every figure into ./figures next to this script
scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir), scriptDir = pwd; end
figDir = fullfile(scriptDir, 'figures');
if ~exist(figDir, 'dir'), mkdir(figDir); end
saveFig = @(name) exportgraphics(gcf, fullfile(figDir, [name '.png']), 'Resolution', 150);
%% 0) Load and inspect an image
if exist('peppers.png','file')
    I_rgb = imread('peppers.png');
else
    I_rgb = repmat(imread('cameraman.tif'),1,1,3); % fallback
end
figure; imshow(I_rgb); title('Original RGB');
saveFig('0a_original_rgb');

% Convert to grayscale (luminance)
if size(I_rgb,3)==3
    I = rgb2gray(I_rgb);
else
    I = I_rgb;
end
figure; imshow(I); title('Grayscale');
saveFig('0b_grayscale');

% Basic info (fixed: original line had I(smile) instead of I(:))
fprintf('Class: %s | Range: [%g, %g] | Size: %d x %d\n', class(I), ...
    double(min(I(:))), double(max(I(:))), size(I,1), size(I,2));
fprintf('Mean: %.1f | Distinct grey levels: %d\n', mean(double(I(:))), numel(unique(I)));

%% 1) Quantization and dynamic range
I8 = I;                              % 8-bit (0..255)
I6 = uint8(floor(double(I)/4)*4);    % ~6 bits (step 4)
I4 = uint8(floor(double(I)/16)*16);  % ~4 bits (step 16)
figure; montage({I8,I6,I4},'Size',[1 3]);
title('Quantization: 8-bit vs ~6-bit vs ~4-bit');
saveFig('1_quantization');
fprintf('Distinct levels  8-bit: %d | ~6-bit: %d | ~4-bit: %d\n', ...
    numel(unique(I8)), numel(unique(I6)), numel(unique(I4)));
fprintf('Mean abs error   ~6-bit: %.2f | ~4-bit: %.2f\n', ...
    mean(abs(double(I8(:))-double(I6(:)))), mean(abs(double(I8(:))-double(I4(:)))));

%% 2) Histogram and contrast stretching
figure;
subplot(1,2,1); imhist(I); title('Histogram (original)');
I_norm = mat2gray(I);                       % scales to [0,1]
I_stretch = imadjust(I,[0.2 0.8],[0 1]);    % stretch mid-range
subplot(1,2,2); imhist(I_stretch); title('Histogram (stretched)');
saveFig('2a_histograms');
figure; montage({I, im2uint8(I_norm), im2uint8(I_stretch)},'Size',[1 3]);
title('Original | Normalized | Contrast-stretched');
saveFig('2b_contrast_stretch');
fprintf('Stretch: std %.1f -> %.1f | clipped to 0: %.1f%% | clipped to 255: %.1f%%\n', ...
    std(double(I(:))), std(double(I_stretch(:))), ...
    100*mean(I_stretch(:)==0), 100*mean(I_stretch(:)==255));

%% 3) Gamma correction (nonlinear amplitude scaling)
I_gamma_low  = imadjust(I,[],[],0.6);  % gamma < 1 brightens
I_gamma_high = imadjust(I,[],[],1.6);  % gamma > 1 darkens
figure; montage({I,I_gamma_low,I_gamma_high},'Size',[1 3]);
title('Gamma: original | gamma=0.6 | gamma=1.6');
saveFig('3_gamma');
fprintf('Mean: original %.1f | gamma 0.6: %.1f | gamma 1.6: %.1f\n', ...
    mean(double(I(:))), mean(double(I_gamma_low(:))), mean(double(I_gamma_high(:))));

%% 4) Sampling and aliasing (downsample then upsample)
scale = 0.1; % 10% of size
I_small = imresize(I, scale, 'nearest');          % naive sampling
I_back  = imresize(I_small, size(I), 'nearest');
figure; montage({I, I_small, I_back}, 'Size', [1 3]);
title('Original | Aggressively downsampled | Upscaled back (aliasing artifacts)');
saveFig('4_sampling_aliasing');
fprintf('Downsampled size: %d x %d\n', size(I_small,1), size(I_small,2));

%% 5) OPTIONAL: Moire demo with a zone plate (frequency rises with radius)
[x, y] = meshgrid(linspace(-1,1,512));
Z = uint8(255 * (0.5 + 0.5*cos(200*(x.^2 + y.^2))));
Z_naive = imresize(imresize(Z, 0.25, 'nearest'), size(Z), 'nearest');   % no filter
Z_aa    = imresize(imresize(Z, 0.25, 'bilinear', 'Antialiasing', true), size(Z), 'bilinear'); % low-pass first
figure; montage({Z, Z_naive, Z_aa}, 'Size', [1 3]);
title('Zone plate | Naive 25% downsample (moire) | Anti-aliased 25% downsample');
saveFig('5_moire_zone_plate');

fprintf('Figures saved to %s\n', figDir);
