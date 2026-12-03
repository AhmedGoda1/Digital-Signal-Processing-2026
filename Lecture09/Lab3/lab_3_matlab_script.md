%% Lab 3: Frequency-Domain Filtering with fft2
% Course: Mathematical Algorithms (DSP) — Image Processing Labs
% -------------------------------------------------------------------------
close all; clear; clc;

if exist('peppers.png', 'file')
    I0 = imread('peppers.png');
else
    I0 = repmat(imread('cameraman.tif'), 1, 1, 3);
end
I = im2double(rgb2gray(I0));
[M, N] = size(I);

%% 1) Magnitude spectrum (log-scale)
F = fft2(I);
Fshift = fftshift(F);
S = log(1 + abs(Fshift));

fig1 = figure('Color', 'w');
subplot(1, 2, 1); imshow(I, []); title('Image');
subplot(1, 2, 2); imshow(S, []); title('Log-magnitude spectrum (centered)');
saveas(fig1, '1_magnitude_spectrum.png');

%% 2) Ideal & Gaussian Low-pass in frequency
[u, v] = meshgrid((-floor(N/2)):(ceil(N/2)-1), (-floor(M/2)):(ceil(M/2)-1));
D = sqrt(u.^2 + v.^2);

D0 = 40; % cutoff radius
H_ideal_LP = double(D <= D0); % ideal circular LP

sigma = 20;
H_gauss_LP = exp(-(D.^2) / (2 * sigma^2));

fig2 = figure('Color', 'w');
montage({H_ideal_LP, H_gauss_LP}, 'Size', [1 2]);
title('Frequency Transfer Functions: Ideal LP (D0=40) | Gaussian LP (sigma=20)');
saveas(fig2, '2_filter_masks.png');

%% 3) Apply LP filters in frequency domain
G_ideal = ifft2(ifftshift(H_ideal_LP .* Fshift));
G_gauss = ifft2(ifftshift(H_gauss_LP .* Fshift));

fig3 = figure('Color', 'w');
montage({I, real(G_ideal), real(G_gauss)}, 'Size', [1 3]);
title('Original | Ideal LP | Gaussian LP (ringing vs smooth)');
saveas(fig3, '3_lowpass_comparison.png');

%% 4) High-pass via complement
H_gauss_HP = 1 - H_gauss_LP;
G_hp = real(ifft2(ifftshift(H_gauss_HP .* Fshift)));
G_hp = mat2gray(G_hp);

fig4 = figure('Color', 'w');
montage({I, G_hp}, 'Size', [1 2]);
title('Original | Gaussian High-pass result');
saveas(fig4, '4_highpass_result.png');

%% 5) Compare spatial vs frequency-domain Gaussian LP
g1d = fspecial('gaussian', [1 7], 1.2);
I_spatial_gauss = imfilter(I, g1d' * g1d, 'replicate');

fig5 = figure('Color', 'w');
montage({I_spatial_gauss, real(G_gauss)}, 'Size', [1 2]);
title('Spatial Gaussian LP | Frequency-domain Gaussian LP');
saveas(fig5, '5_spatial_vs_freq_gauss.png');