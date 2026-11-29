% ------------------------------------------------------------------------
% Lecture 11 / Lab 9 : Tire Stud Detector
%
% Detects metal studs on a tire with image preprocessing and
% connected-component analysis, then classifies each tire as STUDDED or
% NON-STUDDED.
%
% Pipeline:
%   1) read & resize           5) connected components
%   2) grayscale               6) filter by shape + brightness
%   3) tire mask               7) decision rule
%   4) candidate studs         8) visualise (3 panels) + save figure
%
% The key feature that separates real metal studs from bright tread
% highlights is the blob's peak brightness: a metal stud has a bright
% specular core, a rubber/tread highlight does not.
% ------------------------------------------------------------------------

clear; clc; close all;

imageFiles = {'studded_tire.jpeg', 'summer_tire.jpg'};

% ---- tunable parameters (one place) ----
scale        = 0.5;    % resize factor
tireThresh   = 0.60;   % tire is darker than this (0..1)
tophatRadius = 6;      % disk radius for local-contrast (white top-hat)
candContrast = 0.15;   % min local contrast for a candidate pixel
searchErode  = 8;      % shrink tire mask by this (px) to drop rim highlights
minA   = 4;            % min stud area (px)
maxA   = 120;          % max stud area (px)
minCirc = 0.72;        % min circularity 4*pi*A/P^2
maxEcc  = 0.85;        % max eccentricity
minPeak = 0.62;        % min peak brightness of a real stud (0..1)
decideN = 10;          % studs > decideN  ->  STUDDED

if ~exist('figures', 'dir'); mkdir('figures'); end

for i = 1:numel(imageFiles)
    fname = imageFiles{i};
    if ~isfile(fname)                      % fall back to the other extension
        [~, base] = fileparts(fname);
        alt = dir([base '.*']);
        if ~isempty(alt); fname = alt(1).name; end
    end

    % ---------- 1) Read & resize ----------
    I = imread(fname);
    I = imresize(I, scale);

    % ---------- 2) Convert to grayscale ----------
    if ndims(I) == 3
        Igray = rgb2gray(I);
    else
        Igray = I;
    end
    Igray = im2double(Igray);              % 0..1

    % ---------- 3) Create tire mask ----------
    tireMask = Igray < tireThresh;         % tire darker than background
    tireMask = imfill(tireMask, 'holes');  % fill bright details inside tire
    tireMask = bwareafilt(tireMask, 1);    % keep the largest object (the tire)
    tireArea = nnz(tireMask);

    % search only well inside the tire: the lit shoulder/rim reflects light
    searchMask = imerode(tireMask, strel('disk', searchErode));

    % ---------- 4) Candidate studs ----------
    % white top-hat = local brightness above the surrounding rubber
    localContrast = imtophat(Igray, strel('disk', tophatRadius));
    cand = (localContrast > candContrast) & searchMask;
    cand = bwareaopen(cand, minA);         % drop 1-3 px noise
    cand = imfill(cand, 'holes');

    % ---------- 5) Connected components ----------
    CC    = bwconncomp(cand);
    stats = regionprops(CC, Igray, ...
            'Area', 'Perimeter', 'Eccentricity', 'MaxIntensity', 'PixelIdxList');

    % ---------- 6) Filter candidates ----------
    studMask  = false(size(cand));
    studCount = 0;
    for k = 1:numel(stats)
        A = stats(k).Area;
        P = stats(k).Perimeter; if P == 0; P = 1; end
        circ = 4*pi*A / P^2;
        ecc  = stats(k).Eccentricity;
        peak = stats(k).MaxIntensity;
        if A >= minA && A <= maxA && circ >= minCirc && ...
           ecc <= maxEcc && peak >= minPeak
            studCount = studCount + 1;
            studMask(stats(k).PixelIdxList) = true;   % mark accepted stud
        end
    end

    % ---------- 7) Decision rule ----------
    density   = studCount / tireArea * 1e4;   % studs per 10^4 tire px
    isStudded = studCount > decideN;
    if isStudded; label = 'STUDDED'; else; label = 'NON-STUDDED'; end

    fprintf('%-18s studs=%3d  density=%.2f /1e4px  ->  %s\n', ...
        fname, studCount, density, label);

    % ---------- 8) Visualization ----------
    f = figure('Name', fname, 'Color', 'w', 'Position', [100 100 1200 450]);
    subplot(1,3,1);
    imshow(I); title(sprintf('Input: %s', fname), 'Interpreter','none');

    subplot(1,3,2);
    imshow(cand); title('Candidate studs (binary)');

    subplot(1,3,3);
    imshow(I); hold on;
    visboundaries(studMask, 'Color', 'r', 'LineWidth', 0.7);
    if isStudded
        title(sprintf('STUDDED TIRE (studs: %d)', studCount));
    else
        title(sprintf('NON-STUDDED TIRE (studs: %d)', studCount));
    end

    [~, base] = fileparts(fname);
    exportgraphics(f, fullfile('figures', ['result_' base '.png']), 'Resolution', 150);
end
