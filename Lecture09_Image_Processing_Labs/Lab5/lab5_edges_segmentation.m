%% Lab 5: Edge Detection and Segmentation
close all; clear; clc;

scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir), scriptDir = pwd; end
figDir = fullfile(scriptDir, 'figures');
if ~exist(figDir, 'dir'), mkdir(figDir); end
saveFig = @(name) exportgraphics(gcf, fullfile(figDir, [name '.png']), 'Resolution', 150);

I = im2double(rgb2gray(imread('peppers.png')));

%% 1) Basic derivative filters (Sobel, Prewitt)
edges_sobel = edge(I,'Sobel');
edges_prewitt = edge(I,'Prewitt');
figure; montage({edges_sobel, edges_prewitt},'Size',[1 2]);
title('Sobel | Prewitt edges');
saveFig('1_sobel_prewitt');

%% 2) Canny detector (multi-stage)
edges_canny = edge(I,'Canny',[0.05 0.2]);
figure; imshow(edges_canny); title('Canny edges');
saveFig('2_canny');

%% 3) Laplacian of Gaussian (LoG)
edges_log = edge(I,'log');
figure; imshow(edges_log); title('Laplacian of Gaussian edges');
saveFig('3_log');

fprintf('Edge pixels: Sobel %d | Prewitt %d | Canny %d | LoG %d\n', ...
    nnz(edges_sobel), nnz(edges_prewitt), nnz(edges_canny), nnz(edges_log));

%% 4) Edge map -> segmentation (Otsu threshold)
level = graythresh(I); % Otsu method
BW = imbinarize(I,level);
figure; montage({I,BW},'Size',[1 2]);
title('Original | Otsu threshold binary mask');
saveFig('4_otsu');
fprintf('Otsu level: %.3f (grey %d of 255)\n', level, round(255*level));

% Histogram with the Otsu threshold
figure; imhist(I); hold on; xline(level, 'r', 'LineWidth', 2);
title(sprintf('Histogram with Otsu threshold = %.3f', level));
saveFig('4b_otsu_histogram');

%% 5) Label and visualize regions
[L,num] = bwlabel(BW);
RGB = label2rgb(L, 'jet', 'k', 'shuffle');
figure; imshow(RGB); title(['Labeled regions: ',num2str(num)]);
saveFig('5_labeled_regions');
fprintf('Labeled regions: %d\n', num);

fprintf('Figures saved to %s\n', figDir);
