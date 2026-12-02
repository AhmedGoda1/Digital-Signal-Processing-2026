%[text] # Lecture 08 – Option B: Comparing Segmentation Routes on rice.png
%[text] **Question:** On the MATLAB sample image `rice.png`, how do three thresholding routes (global Otsu, background correction + Otsu, adaptive threshold) differ in the number and size of segmented rice grains, and which route can be trusted for this image?
%[text] **Data:** `rice.png` ships with the Image Processing Toolbox (`toolboxdir('images')/imdata/rice.png`). It is a 256 × 256, 8-bit grayscale image of rice grains on a dark background. The illumination is uneven: the background is brighter near the top and darker near the bottom. No noise is added, and no ground-truth mask exists for this image.
%[text] **Fixed settings:** Route 1 is global Otsu on the raw image. Route 2 is background correction (`imopen` with `strel('disk',15)`, subtract, `imadjust`), then Otsu. Route 3 is `adaptthresh` with sensitivity 0.5 on the raw image. All three masks get the same cleaning, `bwareaopen(BW,50)`. Connectivity is the MATLAB default (8). No other setting is changed.
%%
%[text] ## 1. Setup and image
clear; close all;
fprintf('MATLAB %s\n', version);
v = ver('images'); fprintf('Image Processing Toolbox %s\n', v.Version);
outDir = fullfile(pwd, 'results');
if ~exist(outDir, 'dir')
    mkdir(outDir);
end
I = imread('rice.png');
fprintf('Image: rice.png, %d x %d, class %s, range [%d, %d]\n', size(I,1), size(I,2), class(I), min(I(:)), max(I(:)));
%%
%[text] ## 2. Three segmentation routes
%[text] The three routes differ only in how the threshold is chosen. The cleaning step is identical for all of them.
% Route 1: global Otsu on the raw image
T1 = graythresh(I);
BW1 = imbinarize(I, T1);

% Route 2: background correction, contrast stretch, then Otsu
background = imopen(I, strel('disk', 15));
Icorr = imadjust(I - background);
T2 = graythresh(Icorr);
BW2 = imbinarize(Icorr, T2);

% Route 3: locally adaptive threshold, sensitivity 0.5
T3 = adaptthresh(I, 0.5);
BW3 = imbinarize(I, T3);

% Same cleaning for every route
BW1 = bwareaopen(BW1, 50);
BW2 = bwareaopen(BW2, 50);
BW3 = bwareaopen(BW3, 50);

fprintf('Route 1 Otsu level: %.4f (gray %.1f)\n', T1, 255*T1);
fprintf('Route 2 Otsu level on corrected image: %.4f (gray %.1f)\n', T2, 255*T2);
fprintf('Route 3 local threshold range: %.1f to %.1f gray levels\n', 255*min(T3(:)), 255*max(T3(:)));
%%
%[text] ## 3. Background correction
fig = figure('Color', 'w', 'Position', [100 100 1100 360]);
tiledlayout(1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; imshow(I); title('Raw rice.png');
nexttile; imshow(background); title('Background: imopen, disk 15');
nexttile; imshow(Icorr); title('Corrected: imadjust(I - background)');
exportgraphics(fig, fullfile(outDir, 'fig1_background_correction.png'), 'Resolution', 150);
%%
%[text] ## 4. The three masks
fig = figure('Color', 'w', 'Position', [100 100 1100 380]);
tiledlayout(1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
masks = {BW1, BW2, BW3};
names = ["Route 1: global Otsu", "Route 2: background + Otsu", "Route 3: adaptthresh 0.5"];
for k = 1:3
    nexttile; imshow(masks{k}); title(names(k));
end
exportgraphics(fig, fullfile(outDir, 'fig2_three_masks.png'), 'Resolution', 150);
%%
%[text] ## 5. Grain statistics
%[text] Each connected component that remains after `bwareaopen` counts as one "grain". The extra columns help with interpretation. "Bottom quarter" counts components whose centroid lies in rows 193–256, the darkest part of the image. "Large objects" counts components with an area above 1.5 × the route's median area; these are likely to be two or more touching grains. "Border objects" counts components that touch the image edge and are therefore cut off.
routeNames = ["Route 1 global Otsu"; "Route 2 background + Otsu"; "Route 3 adaptthresh 0.5"];
nGrains = zeros(3,1); meanArea = zeros(3,1); stdArea = zeros(3,1); medianArea = zeros(3,1);
nBottom = zeros(3,1); nTop = zeros(3,1); nLarge = zeros(3,1); nBorder = zeros(3,1); fgPercent = zeros(3,1);
areas = cell(3,1); labels = cell(3,1);
for k = 1:3
    cc = bwconncomp(masks{k});
    s = regionprops(cc, 'Area', 'Centroid');
    a = [s.Area];
    c = reshape([s.Centroid], 2, []).';
    areas{k} = a;
    labels{k} = labelmatrix(cc);
    nGrains(k) = cc.NumObjects;
    meanArea(k) = mean(a);
    stdArea(k) = std(a);
    medianArea(k) = median(a);
    nTop(k) = sum(c(:,2) <= 64);
    nBottom(k) = sum(c(:,2) > 192);
    nLarge(k) = sum(a > 1.5*median(a));
    ccInner = bwconncomp(imclearborder(masks{k}));
    nBorder(k) = cc.NumObjects - ccInner.NumObjects;
    fgPercent(k) = 100*nnz(masks{k})/numel(masks{k});
end
results = table(routeNames, nGrains, round(meanArea,1), round(stdArea,1), round(medianArea,1), nTop, nBottom, nLarge, nBorder, round(fgPercent,2), ...
    'VariableNames', {'Route', 'Grains', 'MeanArea_px', 'StdArea_px', 'MedianArea_px', 'TopQuarter', 'BottomQuarter', 'LargeObjects', 'BorderObjects', 'Foreground_pct'});
disp(results)
writetable(results, fullfile(outDir, 'segmentation_results.csv'));
%%
fig = figure('Color', 'w', 'Position', [100 100 900 380]);
edges = 0:20:max(cellfun(@max, areas))+20;
hold on;
cols = lines(3);
for k = 1:3
    histogram(areas{k}, edges, 'DisplayStyle', 'stairs', 'LineWidth', 1.6, 'EdgeColor', cols(k,:));
end
hold off; grid on;
xlabel('Object area (pixels)'); ylabel('Number of objects');
title('Area distribution per route (after bwareaopen 50)');
legend(routeNames, 'Location', 'northeast');
exportgraphics(fig, fullfile(outDir, 'fig3_area_histogram.png'), 'Resolution', 150);
%%
%[text] ## 6. Labelled image (Route 2)
%[text] Each grain found by Route 2 gets its own colour, with its label number at the centroid. Large objects (above 1.5 × median area) are outlined in red.
L2 = labels{2};
s2 = regionprops(L2, 'Centroid', 'Area');
fig = figure('Color', 'w', 'Position', [100 100 700 700]);
imshow(label2rgb(L2, 'jet', 'k', 'noshuffle'));
hold on;
for k = 1:numel(s2)
    text(s2(k).Centroid(1), s2(k).Centroid(2), num2str(k), 'Color', 'w', 'FontSize', 7, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
end
bigMask = ismember(L2, find([s2.Area] > 1.5*median([s2.Area])));
visboundaries(bigMask, 'Color', 'r', 'LineWidth', 1);
hold off;
title(sprintf('Route 2 labelled grains: %d objects (red = area > 1.5 x median)', numel(s2)));
exportgraphics(fig, fullfile(outDir, 'fig4_labelled_route2.png'), 'Resolution', 150);
%%
%[text] ## 7. Checking one region by eye: the dark bottom edge
%[text] The bottom 64 rows (rows 193–256) are the darkest part of the background, so the grains there are also darker. The figure shows the raw image region next to the three masks for the same region.
rows = 193:256;
fig = figure('Color', 'w', 'Position', [100 100 1200 330]);
tiledlayout(1, 4, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; imshow(I(rows,:)); title('Raw image, rows 193-256');
for k = 1:3
    nexttile; imshow(masks{k}(rows,:)); title(names(k));
end
exportgraphics(fig, fullfile(outDir, 'fig5_dark_region_check.png'), 'Resolution', 150);
fprintf('Mean raw background level, top rows 1-32: %.1f, bottom rows 225-256: %.1f\n', ...
    mean(double(background(1:32,:)), 'all'), mean(double(background(225:256,:)), 'all'));
%%
%[text] ## 8. Evidence for the interpretation
%[text] The numbers below support the interpretation in Section 9. They compare the top and bottom of the image and measure how well each mask agrees with Route 2, using the Dice overlap: 1 means identical masks, 0 means no shared pixels.
dice = @(A, B) 2*nnz(A & B)/(nnz(A) + nnz(B));
meanTop = zeros(3,1); meanBottom = zeros(3,1);
for k = 1:3
    s = regionprops(masks{k}, 'Area', 'Centroid');
    a = [s.Area]; c = reshape([s.Centroid], 2, []).';
    meanTop(k) = mean(a(c(:,2) <= 64));
    meanBottom(k) = mean(a(c(:,2) > 192));
end
evidence = table(routeNames, nTop, nBottom, round(meanTop,1), round(meanBottom,1), ...
    round([dice(BW1,BW2); 1; dice(BW3,BW2)], 3), nLarge, ...
    'VariableNames', {'Route', 'GrainsTopQuarter', 'GrainsBottomQuarter', 'MeanAreaTop_px', 'MeanAreaBottom_px', 'DiceVsRoute2', 'LargeObjects'});
disp(evidence)
writetable(evidence, fullfile(outDir, 'region_evidence.csv'));
fprintf('Background estimate: top rows %.1f, bottom rows %.1f gray levels (difference %.1f).\n', ...
    mean(double(background(1:32,:)), 'all'), mean(double(background(225:256,:)), 'all'), ...
    mean(double(background(1:32,:)), 'all') - mean(double(background(225:256,:)), 'all'));
fprintf('Route 1 finds %d grains in the bottom quarter, Route 2 finds %d and Route 3 finds %d.\n', nBottom(1), nBottom(2), nBottom(3));
fprintf('Route 1 mean grain area drops from %.1f px (top) to %.1f px (bottom); Route 2: %.1f to %.1f px.\n', ...
    meanTop(1), meanBottom(1), meanTop(2), meanBottom(2));
%%
%[text] ## 9. Interpretation
%[text] **Uneven illumination is the main problem in this image.** The background estimate from `imopen` is clearly brighter at the top than at the bottom (printed in Section 8). Since the grains sit on that background, grains near the bottom are also darker than grains near the top. A single threshold for the whole image therefore cannot fit both ends.
%[text] **Route 1 (global Otsu)** picks one level for the whole image. In the dark bottom region (Section 7 figure), grains are dimmer than this level, so they are either missed or only their brightest cores survive. Small fragments are then deleted by `bwareaopen(BW,50)`. The evidence table shows this as fewer grains and/or a smaller mean grain area in the bottom quarter than in the top quarter. The mean and standard deviation of area for Route 1 are therefore biased: they describe the well-lit grains plus shrunken dark ones, not the true grain size.
%[text] **Route 2 (background correction + Otsu)** subtracts the estimated background first. The disk of radius 15 is larger than a grain's width, so the opening removes the grains and keeps only the slowly varying background. After subtraction and `imadjust`, the background is roughly flat, so one Otsu threshold works across the whole image. Grains at the top and bottom are detected in the same way. The evidence table lists grain counts and mean areas for the top and bottom quarters, so this can be checked directly against Route 1.
%[text] **Route 3 (adaptthresh, sensitivity 0.5)** compares each pixel with the mean of its local neighbourhood, so it also follows the illumination gradient without an explicit background model. Its Dice overlap with Route 2 shows how similar the two masks are. Where they differ, it is mainly at grain edges and in places where grains are close together, because the local mean there includes neighbouring grains, which moves the threshold and changes the grain outlines and areas.
%[text] **Route I trust for this image: Route 2.** In the dark bottom region it detects the grains that are visible by eye in the raw image, it treats the top and bottom of the image the same way, and every step can be explained: the structuring-element size is chosen to be larger than a grain, and the threshold is a single printed number. Route 3 gives a comparable result but depends on a neighbourhood size and sensitivity that were not tuned for this image. Route 1 is not reliable here, because its result depends on where each grain lies in the illumination gradient.
%[text] ## 10. Limitations
%[text] - **No ground truth.** No hand-labelled mask exists for `rice.png`, so none of the routes can be called "correct". Grain counts and area statistics only show how the routes differ, and judging which is right relies on visual inspection of one region.
%[text] - **Touching grains.** Grains that touch are merged into one connected component. This lowers the grain count and inflates the mean area and especially the standard deviation (see "LargeObjects", components above 1.5 × median area). Separating them would need, for example, a watershed step, which this comparison does not include.
%[text] - **Border grains and the fixed cleaning size.** Grains cut by the image border are counted with partial areas. `bwareaopen(BW,50)` removes any piece smaller than 50 px, whether it is noise or a real but poorly segmented grain, so it hides part of Route 1's failure instead of showing it.
%[text] - **One image.** The results apply to this single image and its particular illumination gradient. A different image could rank the routes differently.

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"inline"}
%---
