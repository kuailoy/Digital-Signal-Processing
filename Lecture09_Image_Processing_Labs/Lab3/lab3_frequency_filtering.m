%% Lab 3: Frequency-Domain Filtering with fft2
% Course: Mathematical Algorithms (DSP) — Image Processing Labs
% -------------------------------------------------------------------------
% - Ideal LP causes ringing (Gibbs) due to hard cutoff.
% - Convolution theorem: spatial convolution <-> frequency multiplication.
% - Compare spatial vs frequency-domain Gaussian LP (should match closely).
% -------------------------------------------------------------------------
close all; clear; clc;

scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir), scriptDir = pwd; end
figDir = fullfile(scriptDir, 'figures');
if ~exist(figDir, 'dir'), mkdir(figDir); end
saveFig = @(name) exportgraphics(gcf, fullfile(figDir, [name '.png']), 'Resolution', 150);

if exist('peppers.png','file')
    I0 = imread('peppers.png');
else
    I0 = repmat(imread('cameraman.tif'),1,1,3);
end
I = im2double(rgb2gray(I0));
[M,N] = size(I);

%% 1) Magnitude spectrum (log-scale), without and with fftshift
F = fft2(I);
Fshift = fftshift(F);
S = log(1 + abs(Fshift));
figure('Position', [100 100 1200 350]);
subplot(1,3,1); imshow(I,[]); title('Image');
subplot(1,3,2); imshow(log(1 + abs(F)),[]); title('Log-magnitude (no fftshift)');
subplot(1,3,3); imshow(S,[]); title('Log-magnitude spectrum (centered)');
saveFig('1_spectrum');

%% 2) Ideal & Gaussian Low-pass in frequency
[u,v] = meshgrid( (-floor(N/2)) : (ceil(N/2)-1), (-floor(M/2)) : (ceil(M/2)-1) );
D = sqrt(u.^2 + v.^2);
D0 = 40; % cutoff radius
H_ideal_LP = double(D <= D0); % ideal circular LP
sigma = 20;
H_gauss_LP = exp(-(D.^2) / (2*sigma^2));
figure; montage({H_ideal_LP, H_gauss_LP}, 'Size', [1 2]);
title('Ideal LP mask (D0=40) | Gaussian LP mask (\sigma=20)');
saveFig('2_lowpass_masks');

%% 3) Apply LP filters in frequency domain
G_ideal = ifft2( ifftshift( H_ideal_LP .* Fshift ) );
G_gauss = ifft2( ifftshift( H_gauss_LP .* Fshift ) );
figure; montage({I, real(G_ideal), real(G_gauss)}, 'Size', [1 3]);
title('Original | Ideal LP | Gaussian LP (ringing vs smooth)');
saveFig('3_lowpass_results');

%% 4) High-pass via complement
H_gauss_HP = 1 - H_gauss_LP;
G_hp = real( ifft2( ifftshift( H_gauss_HP .* Fshift ) ) );
G_hp = mat2gray(G_hp);
figure; montage({I, G_hp}, 'Size', [1 2]);
title('Original | Gaussian High-pass result');
saveFig('4_highpass');

%% 5) Compare spatial vs frequency-domain Gaussian LP
g1d = fspecial('gaussian',[1 7], 1.2);
I_spatial_gauss = imfilter(I, g1d'*g1d, 'replicate');
figure; montage({I_spatial_gauss, real(G_gauss)}, 'Size', [1 2]);
title('Spatial Gaussian LP | Frequency-domain Gaussian LP');
saveFig('5a_spatial_vs_frequency');

% sigma = 20 (frequency) is NOT the same filter as sigma = 1.2 (pixels).
% A spatial Gaussian with sigma s has frequency response
% exp(-2*pi^2*s^2*((u/N)^2 + (v/M)^2)), so build the matched mask:
s = 1.2;
H_matched = exp(-2*pi^2*s^2*((u/N).^2 + (v/M).^2));
G_matched = real(ifft2(ifftshift(H_matched .* Fshift)));
I_spatial_circ = imfilter(I, g1d'*g1d, 'circular');   % fft2 assumes periodic edges
fprintf('Spatial (s=1.2) vs freq (sigma=20): max diff %.4f\n', max(abs(I_spatial_gauss(:) - real(G_gauss(:)))));
fprintf('Spatial (s=1.2) vs matched freq mask: max diff %.4f\n', max(abs(I_spatial_circ(:) - G_matched(:))));
figure; montage({I_spatial_circ, G_matched}, 'Size', [1 2]);
title('Spatial Gaussian (\sigma=1.2) | Matched frequency-domain Gaussian');
saveFig('5b_spatial_vs_matched_frequency');

fprintf('Figures saved to %s\n', figDir);
