README.md# Lab 1: Image as a 2D Signal (Sampling, Quantization, Histograms, Enhancement)

## 0) Load and Inspect an Image
![Original RGB](0a_original_rgb.png)
![Grayscale](0b_grayscale.png)

* **Explanation:** The test image (`peppers.png`, size $384 \times 512 \times 3$, class `uint8`) is loaded and converted from RGB to a 2D grayscale luminance matrix ($384 \times 512$) with pixel intensities in the range $[0, 255]$. Treating an image as a 2D discrete signal $I[m, n]$ maps spatial coordinates $(m, n)$ to amplitude values.

---

## 1) Quantization and Dynamic Range
![Quantization](1_quantization.png)

* **Explanation:** Reducing bit-depth reduces the number of discrete amplitude levels available to represent pixel brightness:
  * **8-bit (`I8`):** $2^8 = 256$ gray levels (step size $1$) — smooth continuous gradients.
  * **~6-bit (`I6`):** $2^6 = 64$ gray levels (step size $4$) — subtle stepping begins on smooth surfaces.
  * **~4-bit (`I4`):** $2^4 = 16$ gray levels (step size $16$) — severe false contours and stair-stepping appear across smooth curves.

---

## 2) Histogram and Contrast Stretching
![Histograms](2a_histograms.png)
![Contrast Stretching](2b_contrast_stretching.png)

* **Explanation:** `imadjust(I, [0.2 0.8], [0 1])` applies a **linear piecewise mapping** that expands mid-tone intensities $[51, 204]$ across the full $[0, 255]$ dynamic range while clipping values below $0.2$ to pure black ($0$) and values above $0.8$ to pure white ($255$). In the stretched histogram, bins spread out wider across the entire axis with visible spacing gaps between quantized levels, increasing local contrast in mid-tone textures.

---

## 3) Gamma Correction (Nonlinear Amplitude Scaling)
![Gamma Correction](3_gamma_correction.png)

* **Explanation:** Unlike linear contrast stretching, gamma correction applies a nonlinear power-law curve $I_{\text{out}} = I_{\text{in}}^{\gamma}$ while keeping $0$ and $1$ anchored:
  * **$\gamma = 0.6$ ($\gamma < 1$):** Expands dark shadow values upward, brightening dark regions and revealing shadow detail without clipping highlights.
  * **$\gamma = 1.6$ ($\gamma > 1$):** Compresses dark and mid-tone values downward, darkening the overall image and deepening shadows.

---

## 4) Sampling and Aliasing (Downsample then Upsample)
![Sampling and Aliasing](4_sampling_aliasing.png)

* **Explanation:** Downsampling the image to $10\%$ of its original resolution (`scale = 0.1`) using nearest-neighbor interpolation discards $90\%$ of the spatial samples along each axis without low-pass filtering. Upscaling back to the original dimensions cannot recover lost high-frequency edges, producing severe blockiness (pixelation) and jagged diagonal edges ("jaggies").

---

## 5) Optional: Moiré Interference Demo
![Moiré Demo](5_moire_demo.png)

* **Explanation:** Subsampling a periodic high-frequency striped pattern without an anti-aliasing filter causes spatial frequencies above the new Nyquist limit to fold back into lower frequencies, creating false diagonal interference bands (moiré patterns) that do not exist in the original image.

---

## 6) Short Reflections

1. **Relate bit-depth to visible banding/posterization:**
   * Quantization maps continuous brightness values onto $2^B$ discrete steps. When bit-depth drops from 8 bits ($256$ levels) to 4 bits ($16$ levels), adjacent pixels that originally differed slightly in brightness are forced into the same intensity bucket, while neighboring buckets jump by $16$ units. On smooth curved surfaces (such as the rounded skin of the peppers), this creates sharp, artificial step edges known as **banding** or **posterization**.

2. **How contrast stretching changes the histogram and visibility of details:**
   * Linear contrast stretching spreads the concentrated mid-tone cluster of histogram bins across the full $[0, 255]$ range (leaving small empty gaps between stretched bins) and piles clipped extreme pixels into spikes at $0$ and $255$. Visually, subtle mid-tone variations and surface textures become much easier to distinguish, though detail inside the clipped shadow ($<0.2$) and highlight ($>0.8$) tails is permanently lost.

3. **Explain why aggressive downsampling causes aliasing (referencing Nyquist):**
   * According to the **2D Nyquist–Shannon sampling theorem**, the spatial sampling rate $f_s$ must be at least twice the highest spatial frequency $f_{\max}$ present in the image ($f_s > 2 f_{\max}$). Downsampling by $10\times$ reduces the spatial sampling frequency by a factor of $10$, lowering the Nyquist limit $f_N = f_s / 2$ accordingly. Because nearest-neighbor resizing does not apply a low-pass anti-aliasing pre-filter to remove fine details above the new Nyquist limit, high-frequency edges and textures fold back into the baseband as false low-frequency artifacts (jagged edges, distortion, and moiré patterns).