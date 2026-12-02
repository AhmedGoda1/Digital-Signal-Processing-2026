# Lecture 08 – Option B: Comparing Segmentation Routes (rice.png)

## 1. Selected Option & Question
**Option B – Compare segmentation routes.**

On `rice.png`, how do three thresholding routes (global Otsu, background correction + Otsu, adaptive threshold) differ in the number and size of segmented rice grains, and which route can be trusted for this image?

## 2. Data
| Image | Description |
| :--- | :--- |
| `rice.png` | MATLAB sample image shipped with the Image Processing Toolbox (`toolboxdir('images')/imdata/rice.png`). 256 × 256, 8-bit grayscale rice grains on a dark background with **uneven illumination** (brighter at the top, darker at the bottom). Used as supplied, without added noise. Not uploaded to this repository. |

## 3. Settings
| Route | Steps (exactly as specified) |
| :--- | :--- |
| Route 1 | `graythresh(I)` → `imbinarize(I, T1)` on the raw image (global Otsu) |
| Route 2 | `background = imopen(I, strel('disk',15))` → `imadjust(I - background)` → `graythresh` → `imbinarize` |
| Route 3 | `T3 = adaptthresh(I, 0.5)` → `imbinarize(I, T3)` on the raw image |
| Cleaning (all routes) | `bwareaopen(BW, 50)`; connected components with default 8-connectivity |

* **MATLAB version:** {{MATLAB_VERSION}}
* **Image Processing Toolbox:** {{IPT_VERSION}}
* **Otsu levels:** Route 1 = {{T1}}, Route 2 (on corrected image) = {{T2}}

## 4. How to Run
1. Open MATLAB (R2025a or newer, with the Image Processing Toolbox) and set the current folder to `Lecture08`.
2. Open `analysis.mlx` and click **Run** (Live Editor tab → Run). `rice.png` is loaded from the toolbox path, so no image file is needed.
3. Figures and tables are written to `results/`.

`analysis.pdf` is an export of the executed Live Script, readable on GitHub without MATLAB. The folder `build/` contains the plain-text source (`analysis_source.m`) and `build_live_script.m`, which regenerates `analysis.mlx`, runs it, exports `analysis.pdf` and writes this README in one step: `run build/build_live_script.m`.

## 5. Results
| Route | Grains | Mean area (px) | Std of area (px) | Median area (px) | Grains in bottom quarter | Large objects (> 1.5 × median) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
{{TABLE}}

Full tables: `results/segmentation_results.csv` and `results/region_evidence.csv`.

### Background correction
![Background correction](results/fig1_background_correction.png)

### The three masks (after `bwareaopen(BW,50)`)
![Three masks](results/fig2_three_masks.png)

### Area distribution
![Area histogram](results/fig3_area_histogram.png)

### Labelled image (Route 2)
![Labelled Route 2](results/fig4_labelled_route2.png)

### Region checked by eye: dark bottom edge (rows 193–256)
![Dark region check](results/fig5_dark_region_check.png)

## 6. Main Conclusion
The image has a strong illumination gradient: the estimated background is {{BG_DIFF}} gray levels darker at the bottom than at the top. **Route 1 (global Otsu)** applies one threshold to the whole image and loses the darker grains near the bottom edge: it finds {{R1_BOTTOM}} grains in the bottom quarter, compared with {{R2_BOTTOM}} for Route 2. **Route 2 (background correction + Otsu)** flattens the background first, so one threshold works everywhere. **Route 3 (adaptthresh 0.5)** also follows the gradient (Dice overlap with Route 2 = {{DICE3}}) but depends on an untuned neighbourhood and sensitivity. **I trust Route 2 for this image:** it detects the grains visible by eye in the dark region, it treats the top and bottom of the image the same way, and each step can be explained.

## 7. Limitation
There is **no ground-truth mask** for `rice.png`, so the counts and area statistics show how the routes *differ*, not which one is correct. In addition, **touching grains** are merged into single components ({{R2_LARGE}} large objects in Route 2). This lowers the grain count and inflates the mean and especially the standard deviation of area. Separating them would need, for example, a watershed step.

## 8. Use of AI Assistance
I used Claude (Anthropic) as support for this assignment. It helped me structure the Live Script, write the MATLAB code for the three routes, statistics and figures, and draft the written explanations and this README. I ran the Live Script in my own MATLAB installation, checked the printed numbers and figures (including the dark bottom region by eye), and made sure I can explain each step.
