%% Lab 8: Hybrid Traditional + AI Pipeline
% Traditional K-means colour segmentation isolates the object, then a
% pre-trained CNN (SqueezeNet) classifies it. Several inputs are compared to
% test whether isolating the object first helps the classifier.
close all; clear; clc;
rng(0);   % K-means starts from random centres: fix them

scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir), scriptDir = pwd; end
figDir = fullfile(scriptDir, 'figures');
if ~exist(figDir, 'dir'), mkdir(figDir); end
saveFig = @(name) exportgraphics(gcf, fullfile(figDir, [name '.png']), 'Resolution', 150);

%% Section 1: Load image and AI network
targetImage = imread('peppers.png');
disp('Loading pre-trained AI network (SqueezeNet)...');
[net, classNames] = imagePretrainedNetwork("squeezenet");   % current API (squeezenet/classify are deprecated)
inputSize = net.Layers(1).InputSize;
disp('Network loaded.');

% classify one RGB image -> label, confidence, top-5 table
classifyImg = @(im) topk(predict(net, single(imresize(im, inputSize(1:2)))), classNames);

%% Section 2: Traditional method (colour segmentation with K-means)
disp('Applying traditional color segmentation (K-Means)...');
imgLab = rgb2lab(targetImage);
ab = im2single(imgLab(:,:,2:3));
pixelLabels = imsegkmeans(ab, 2);              % cluster into 2 colours

% Which cluster is the object? The original code assumes cluster 2, but the
% cluster numbers are arbitrary. Pick the cluster that touches the image border least.
border = false(size(pixelLabels)); border([1 end], :) = true; border(:, [1 end]) = true;
borderShare = arrayfun(@(k) mean(pixelLabels(border) == k), 1:2);
[~, objCluster] = min(borderShare);
mask = pixelLabels == objCluster;
fprintf('Object cluster = %d (border share %.2f vs %.2f)\n', objCluster, borderShare(objCluster), borderShare(3-objCluster));

isolatedObject = targetImage;
isolatedObject(repmat(~mask, 1, 1, 3)) = 0;    % background -> black

% Variant: clean the mask (largest object, holes filled) and crop to it
maskClean = bwareafilt(imfill(imopen(mask, strel('disk', 5)), 'holes'), 1);
bb = regionprops(maskClean, 'BoundingBox').BoundingBox;
isolatedClean = targetImage; isolatedClean(repmat(~maskClean, 1, 1, 3)) = 0;
croppedObject = imcrop(isolatedClean, bb);

% Variant: K = 3 and remove only the background cluster (the one touching the
% border most). With K = 2 the green peppers and garlic fall into the background.
labels3 = imsegkmeans(ab, 3);
share3 = arrayfun(@(k) mean(labels3(border) == k), 1:3);
[~, bgCluster] = max(share3);
mask3 = imfill(bwareaopen(labels3 ~= bgCluster, 500), 'holes');
isolated3 = targetImage; isolated3(repmat(~mask3, 1, 1, 3)) = 0;

%% Section 3: AI classification of several inputs
disp('Running AI classification...');
inputs = {targetImage, isolatedObject, isolatedClean, croppedObject, isolated3};
names  = {'Original (no segmentation)', 'K-means K=2 (as given)', 'K=2 cleaned (largest object)', 'K=2 cleaned + cropped', 'K=3, background removed'};
res = cell(numel(inputs), 1);
fprintf('\n--- Hybrid Pipeline Results ---\n');
for k = 1:numel(inputs)
    res{k} = classifyImg(inputs{k});
    fprintf('%-30s -> %-16s (%.1f%%) | top-5: %s\n', names{k}, res{k}.label(1), 100*res{k}.score(1), ...
        strjoin(arrayfun(@(j) sprintf('%s %.0f%%', res{k}.label(j), 100*res{k}.score(j)), 1:5, 'UniformOutput', false), ', '));
end

%% Section 4: Results figure
figure('Position', [100 100 1100 800]);
subplot(2, 2, 1); imshow(targetImage); title('Original Image');
subplot(2, 2, 2); imshow(mask); title('Traditional Mask (K-Means)');
subplot(2, 2, 3); imshow(isolatedObject); title('Isolated Object (Input to AI)');
subplot(2, 2, 4); imshow(imresize(isolatedObject, inputSize(1:2)));
title(sprintf('Resized input -> %s (%.1f%%)', res{2}.label(1), 100*res{2}.score(1)));
saveFig('1_hybrid_pipeline');

figure('Position', [100 100 1700 380]);
for k = 1:numel(inputs)
    subplot(1, numel(inputs), k); imshow(imresize(inputs{k}, inputSize(1:2)));
    title({names{k}, sprintf('%s (%.1f%%)', res{k}.label(1), 100*res{k}.score(1))}, 'FontSize', 9);
end
saveFig('2_input_comparison');

fprintf('Figures saved to %s\n', figDir);

%% Helper: top-5 classes from a score vector
function t = topk(scores, classNames)
    [s, i] = sort(gather(extractdata_if(scores)), 'descend');
    t.label = reshape(string(classNames(i(1:5))), 1, []);
    t.score = s(1:5);
end
function x = extractdata_if(x)
    if isa(x, 'dlarray'), x = extractdata(x); end
    x = double(x(:)');
end
