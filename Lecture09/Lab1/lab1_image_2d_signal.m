%% Lab 1: Image as a 2D Signal (Sampling, Quantization, Histograms, Enhancement)
close all; clear; clc;

%% 0) Load and inspect an image
if exist('peppers.png', 'file')
    I_rgb = imread('peppers.png');
else
    I_rgb = repmat(imread('cameraman.tif'), 1, 1, 3); % fallback
end

fig0a = figure('Color', 'w');
imshow(I_rgb);
title('Original RGB');
saveas(fig0a, '0a_original_rgb.png');

% Convert to grayscale (luminance)
if size(I_rgb, 3) == 3
    I = rgb2gray(I_rgb);
else
    I = I_rgb;
end

fig0b = figure('Color', 'w');
imshow(I);
title('Grayscale');
saveas(fig0b, '0b_grayscale.png');

% Basic info
fprintf('Class: %s | Range: [%g, %g] | Size: %d x %d\n', ...
    class(I), double(min(I(:))), double(max(I(:))), size(I,1), size(I,2));

%% 1) Quantization and dynamic range
I8 = I;                              % 8-bit (256 levels, step 1)
I6 = uint8(floor(double(I)/4)*4);    % ~6 bits (64 levels, step 4)
I4 = uint8(floor(double(I)/16)*16);  % ~4 bits (16 levels, step 16)

fig1 = figure('Color', 'w');
montage({I8, I6, I4}, 'Size', [1 3]);
title('Quantization: 8-bit vs ~6-bit vs ~4-bit');
saveas(fig1, '1_quantization.png');

%% 2) Histogram and contrast stretching
fig2a = figure('Color', 'w');
subplot(1,2,1); imhist(I); title('Histogram (original)');
I_norm = mat2gray(I);                         % scales to [0,1]
I_stretch = imadjust(I, [0.2 0.8], [0 1]);    % stretch mid-range
subplot(1,2,2); imhist(I_stretch); title('Histogram (stretched)');
saveas(fig2a, '2a_histograms.png');

fig2b = figure('Color', 'w');
montage({I, im2uint8(I_norm), im2uint8(I_stretch)}, 'Size', [1 3]);
title('Original | Normalized | Contrast-stretched');
saveas(fig2b, '2b_contrast_stretching.png');

%% 3) Gamma correction (nonlinear amplitude scaling)
I_gamma_low  = imadjust(I, [], [], 0.6); % gamma < 1 brightens shadows
I_gamma_high = imadjust(I, [], [], 1.6); % gamma > 1 darkens / adds contrast

fig3 = figure('Color', 'w');
montage({I, I_gamma_low, I_gamma_high}, 'Size', [1 3]);
title('Gamma: original | gamma=0.6 | gamma=1.6');
saveas(fig3, '3_gamma_correction.png');

%% 4) Sampling and aliasing (downsample then upsample)
scale = 0.1; % 10% of size
I_small = imresize(I, scale, 'nearest');          % naive sampling (no anti-aliasing)
I_back  = imresize(I_small, size(I), 'nearest');  % upscaled back

fig4 = figure('Color', 'w');
montage({I, I_small, I_back}, 'Size', [1 3]);
title('Original | Aggressively downsampled | Upscaled back (aliasing artifacts)');
saveas(fig4, '4_sampling_aliasing.png');

%% 5) OPTIONAL: Moiré demo (synthetic high-frequency striped pattern)
[X, Y] = meshgrid(1:256, 1:256);
I_stripes = uint8(127.5 * (1 + sin(2*pi*(0.22*X + 0.08*Y))));
I_stripes_down = imresize(I_stripes, 0.25, 'nearest');
I_stripes_up   = imresize(I_stripes_down, size(I_stripes), 'nearest');

fig5 = figure('Color', 'w');
montage({I_stripes, I_stripes_up}, 'Size', [1 2]);
title('Optional Moiré Demo: Original High-Frequency Stripes vs Downsampled/Upscaled');
saveas(fig5, '5_moire_demo.png');