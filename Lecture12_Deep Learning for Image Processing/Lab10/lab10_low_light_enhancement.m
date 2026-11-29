%% Lab 10: "Learning to See in the Dark" pretrained network on my own dark image
% Uses the pretrained low-light enhancement network WITHOUT downloading the
% SID dataset or training.
% 1) Download pretrained model (small .zip) if needed.
% 2) Load the trained network.
% 3) Simulate a dark + noisy image from Example_03.png.
% 4) Run the network and compare results.
% MY CHANGE (step 4 of the assignment): Example_03 is already a real
% low-light photo (mean brightness 0.046), so darkening it 33x more and adding
% noise destroys it. Change: darkFactor = 1 and no added noise (feed the real
% dark image as it is), then a mild imadjust contrast stretch on the output.
% The given setting and a middle setting are kept for comparison.
clear; clc; close all;

scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir), scriptDir = pwd; end
figDir = fullfile(scriptDir, 'figures');
if ~exist(figDir, 'dir'), mkdir(figDir); end
saveFig = @(name) exportgraphics(gcf, fullfile(figDir, [name '.png']), 'Resolution', 150);
rng(0);

%% 1) Download pretrained network (only once)
dataDir = fullfile(tempdir, "Sony2025");
if ~exist(dataDir, "dir"), mkdir(dataDir); end
modelFile = fullfile(dataDir, "trainedLowLightCameraPipelineNet.mat");
if ~isfile(modelFile)
    fprintf("Downloading pretrained low-light model...\n");
    modelURL = "https://ssd.mathworks.com/supportfiles/" + ...
        "vision/data/trainedLowLightCameraPipelineDlnetwork.zip";
    zipFile = fullfile(dataDir, "trainedLowLightCameraPipelineDlnetwork.zip");
    websave(zipFile, modelURL);
    unzip(zipFile, dataDir);
    fprintf("Download complete. Model saved in:\n%s\n", dataDir);
end

%% 2) Load pretrained network
load(modelFile, "netTrained");

%% 3) Read my image
I = imread(fullfile(scriptDir, "Example_03.png"));
if size(I, 3) == 1, I = repmat(I, 1, 1, 3); end     % grayscale -> 3 channels
I = im2single(imresize(I, [512 512]));

%% 4)-9) Run for the original setting and for my change
settings = struct('name', {'given', 'darker_0.15', 'changed'}, 'darkFactor', {0.03, 0.15, 1}, ...
                  'noiseVar', {0.002, 0.002, 0}, 'post', {false, false, true});
for k = 1:numel(settings)
    st = settings(k);
    % 4) Simulate a very dark, noisy low-light image
    I_dark = I * st.darkFactor;
    I_dark_noisy = I_dark;
    if st.noiseVar > 0, I_dark_noisy = imnoise(I_dark, "gaussian", 0, st.noiseVar); end

    % 5) 4-channel "fake RAW" input (grayscale copied into 4 channels)
    rawFake = repmat(rgb2gray(I_dark_noisy), 1, 1, 4);

    % 6) dlarray with format "SSCB"
    input = dlarray(rawFake, "SSCB");
    if canUseGPU, input = gpuArray(input); end

    % 7) Run the pretrained network
    out = predict(netTrained, input);

    % 8) Back to a normal image
    out = im2uint8(squeeze(gather(extractdata(out))));
    if st.post
        out = imadjust(out, stretchlim(out, [0.01 0.99]));
    end

    % 9) Show original, low-light and enhanced side by side
    figure('Position', [100 100 1300 450]);
    subplot(1,3,1); imshow(I); title("My input (Example\_03.png)");
    subplot(1,3,2); imshow(I_dark_noisy); title(sprintf("Network input (darkFactor %.2f, noise var %.3f)", st.darkFactor, st.noiseVar));
    subplot(1,3,3); imshow(out);
    if st.post, title("Network output + imadjust"); else, title("Network output (enhanced)"); end
    saveFig(sprintf('%d_result_%s', k, st.name));

    fprintf('%-8s darkFactor %.2f | mean brightness: input %.3f, dark %.3f, output %.3f\n', st.name, ...
        st.darkFactor, mean(I(:)), mean(I_dark_noisy(:)), mean(im2single(out(:))));
end
fprintf('Figures saved to %s\n', figDir);
