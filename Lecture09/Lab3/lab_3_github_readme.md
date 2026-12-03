# Lab 3: Frequency-Domain Filtering with `fft2`

## 1) Magnitude Spectrum (Log-Scale)
![Log-Magnitude Spectrum](1_magnitude_spectrum.png)

* **Explanation:** Computing `fft2(I)` transforms the 2D spatial image into its 2D Discrete Fourier Transform (DFT). Applying `fftshift` moves the zero-frequency (DC) component to the center of the spectrum, while taking `log(1 + abs(Fshift))` compresses the large dynamic range of Fourier coefficients so low-energy high-frequency details become visible alongside the bright central DC peak.

## 2) Ideal & Gaussian Low-Pass Transfer Functions
![Frequency Transfer Functions](2_filter_masks.png)

* **Explanation:** Two radial frequency filters are defined as functions of Euclidean distance $D(u, v) = \sqrt{u^2 + v^2}$ from the spectrum center:
  * **Ideal Low-Pass ($D_0 = 40$):** A binary circular mask ($1$ inside radius $40$, $0$ outside) with an infinitely sharp cutoff discontinuity.
  * **Gaussian Low-Pass ($\sigma = 20$):** A smooth exponential roll-off $H(u, v) = e^{-D^2 / (2\sigma^2)}$ with no abrupt cutoff transition.

## 3) Applying Low-Pass Filters in the Frequency Domain
![Low-Pass Comparison](3_lowpass_comparison.png)

* **Explanation:** Multiplying the centered spectrum `Fshift` element-wise by each transfer function and inverting via `ifft2(ifftshift(...))` demonstrates the **2D Convolution Theorem**:
  * **Ideal LP:** Removes high-frequency noise and detail, but introduces pronounced concentric ripples ("ringing") around sharp object edges.
  * **Gaussian LP:** Produces smooth, natural blurring without any ringing artifacts.

## 4) High-Pass Filtering via Complement
![Gaussian High-Pass](4_highpass_result.png)

* **Explanation:** Subtracting the Gaussian low-pass transfer function from unity ($H_{\text{HP}} = 1 - H_{\text{LP}}$) attenuates the DC component and slowly varying regions while preserving rapid intensity transitions, isolating fine edges and surface textures.

## 5) Spatial vs. Frequency-Domain Gaussian Low-Pass
![Spatial vs Frequency Gaussian LP](5_spatial_vs_freq_gauss.png)

* **Explanation:** By the Convolution Theorem, spatial convolution with a Gaussian kernel corresponds to frequency-domain multiplication with a Gaussian transfer function. Both outputs produce smooth, ringing-free low-pass blurring (with `G_gauss` appearing slightly more blurred here because its frequency-domain spread $\sigma_f = 20$ corresponds to a wider spatial equivalent than the $7 \times 7$, $\sigma_s = 1.2$ spatial kernel).

## 6) Reflections

1. **Why does an Ideal Low-Pass filter cause ringing (Gibbs phenomenon)?**
   * A sharp step discontinuity in the frequency domain (a circular "brick-wall" cutoff at $D_0$) has an inverse 2D Fourier transform proportional to a Bessel/$\text{sinc}$-like radial function ($J_1(2\pi D_0 r)/r$) with strong positive and negative oscillating sidelobes. Convolving the image with these sidelobes in the spatial domain produces oscillatory overshoot and undershoot ripples parallel to sharp edges—known as the **Gibbs phenomenon**.

2. **What does `fftshift` do visually?**
   * Raw `fft2` output places the DC ($0\text{ Hz}$) and low-frequency components at the four corners of the matrix and the highest frequencies in the middle. `fftshift` swaps quadrants diagonally so that the bright DC peak sits at the center of the image, low frequencies radiate outward near the middle, and high frequencies lie toward the outer edges—making radial filter design and spectral inspection intuitive.

3. **When is frequency-domain filtering computationally preferable?**
   * Direct 2D spatial convolution costs $O(M N K^2)$ operations for an $M \times N$ image and a $K \times K$ kernel, whereas FFT-based filtering costs $O(M N \log_2(MN))$ regardless of kernel size. Frequency-domain filtering becomes faster whenever the spatial kernel is **large** (typically $K \gtrsim 15\text{–}20$ pixels and non-separable) or when applying **multiple filters** to the same image (since the forward FFT only needs to be computed once).

## GitHub Push Commands
```powershell
git add Lab03
git commit -m "Complete Lab 3: Frequency-Domain Filtering with fft2"
git push origin main
```