%% Lab 2: 2D Convolution & FIR Filters (Blur, Sharpen, Edges)
% Course: Mathematical Algorithms (DSP) — Image Processing Labs
% - Kernel = impulse response h[m,n].
% - Prefer Gaussian over large box for smoother frequency response.
% - Discuss separability (two 1D passes) and boundary handling.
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

%% 1) Delta image & impulse response
delta = zeros(101,101); delta(51,51) = 1;
h_avg = ones(3,3)/9;
H_vis = conv2(delta, h_avg, 'same');
figure; imagesc(H_vis(46:56,46:56)); axis image off; colorbar;   % zoom on the centre
title('Impulse response of 3x3 average');
saveFig('1_impulse_response');

%% 2) Low-pass: box vs Gaussian, separability
h_box3 = ones(3,3)/9;
h_box7 = ones(7,7)/49;
sigma = 1.2;
g1d = fspecial('gaussian',[1 7], sigma);
h_gauss = g1d'*g1d; % separable
I_box3  = imfilter(I, h_box3, 'replicate');
I_box7  = imfilter(I, h_box7, 'replicate');
I_gauss = imfilter(I, h_gauss, 'replicate');
figure; montage({I, I_box3, I_box7, I_gauss},'Size',[1 4]);
title('Original | Box 3x3 | Box 7x7 | Gaussian (separable)');
saveFig('2_lowpass_box_vs_gauss');

% Separability check: two 1D passes give the same result as one 2D pass
I_sep = imfilter(imfilter(I, g1d, 'replicate'), g1d', 'replicate');
fprintf('Separable vs 2D Gaussian max diff: %g\n', max(abs(I_sep(:)-I_gauss(:))));
fprintf('Multiplies per pixel: 2D 7x7 = %d | separable 2x7 = %d\n', 49, 14);

% Frequency responses: box has side lobes, Gaussian does not
Hb = abs(fftshift(fft(ones(1,7)/7, 256)));
Hg = abs(fftshift(fft(g1d, 256)));
w = linspace(-0.5, 0.5, 256);
figure; plot(w, Hb, w, Hg, 'LineWidth', 1.5); grid on;
xlabel('Normalized frequency (cycles/pixel)'); ylabel('|H|');
legend('Box 7', 'Gaussian 7 (\sigma=1.2)'); title('1D frequency response');
saveFig('2b_frequency_response');

%% 3) Unsharp masking (sharpen)
I_blur = imfilter(I, h_gauss, 'replicate');
mask = I - I_blur; % high-frequency
gain = 1.0;
I_sharp = max(min(I + gain*mask,1),0);
figure; montage({I, I_blur, mat2gray(mask), I_sharp},'Size',[1 4]);
title('Original | Blur | High-freq mask | Sharpened');
saveFig('3_unsharp_masking');

%% 4) Edges: Sobel & Laplacian
h_sobel_x = fspecial('sobel');
h_sobel_y = h_sobel_x';
Gx = imfilter(I, h_sobel_x, 'replicate');
Gy = imfilter(I, h_sobel_y, 'replicate');
Gmag = hypot(Gx, Gy);
h_lap = fspecial('laplacian', 0.2);
I_lap = imfilter(I, h_lap, 'replicate');
figure; montage({mat2gray(Gx), mat2gray(Gy), mat2gray(Gmag), mat2gray(I_lap)},'Size',[1 4]);
title('Sobel Gx | Sobel Gy | Gradient magnitude | Laplacian');
saveFig('4_edges_sobel_laplacian');

%% 5) Correlation vs convolution (kernel flip)
C1 = conv2(I, h_box3, 'same');
C2 = imfilter(I, h_box3, 'conv', 'same'); % 'conv' flips internally
diff_val = max(abs(C1(:)-C2(:)));
fprintf('Max difference (conv2 vs imfilter with conv): %g\n', diff_val);
% With a non-symmetric kernel, correlation and convolution differ
C3 = imfilter(I, h_sobel_x, 'corr');
C4 = imfilter(I, h_sobel_x, 'conv');
fprintf('Sobel: corr vs conv max diff: %g (kernel flip changes sign)\n', max(abs(C3(:)-C4(:))));

%% 6) Boundary handling
I_zero = imfilter(I, h_box7, 0);
I_rep  = imfilter(I, h_box7, 'replicate');
I_sym  = imfilter(I, h_box7, 'symmetric');
I_cir  = imfilter(I, h_box7, 'circular');
figure; montage({I_zero, I_rep, I_sym, I_cir},'Size',[2 2]);
title('Boundary (7x7 box): zeros | replicate | symmetric | circular');
saveFig('6_boundary_handling');

% A large kernel reaches further outside the image, so the modes differ clearly
h_box31 = ones(31,31)/31^2;
B = {imfilter(I, h_box31, 0), imfilter(I, h_box31, 'replicate'), ...
     imfilter(I, h_box31, 'symmetric'), imfilter(I, h_box31, 'circular')};
figure; montage(B,'Size',[2 2]);
title('Boundary (31x31 box): zeros | replicate | symmetric | circular');
saveFig('6b_boundary_handling_large_kernel');

fprintf('Figures saved to %s\n', figDir);
