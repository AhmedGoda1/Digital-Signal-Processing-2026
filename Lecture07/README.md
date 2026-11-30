# Lecture 07 – Option B: Comparing Noise Reduction Settings (Spectral Gating)

## 1. Selected Option & Question
**Option B – Compare noise reduction settings.**

On the lecture notebook's noisy speech example, how does spectral gating with `prop_decrease = 0.5` compare with `prop_decrease = 1.0` in reference-based SNR, residual noise and speech distortion, and which setting suits this example better?

## 2. Data
| File | Description |
| :--- | :--- |
| `data/05_speech.wav` | Clean speech reference from the course package (`Audio_Course_Student_Package/data/demo/05_speech.wav`). 16 kHz mono PCM, 11.0 s, one English speaker. The notebook checks its SHA-256 (`fa9c0095…70cd68`) against the package hash list. |
| Noisy input (generated) | Built in the notebook exactly as in cell 18 of `Audio_Course_Student.ipynb`: 0.5 s of silence prepended, seeded white Gaussian noise (seed 42) at a nominal 5 dB SNR, a 50 Hz hum (amplitude 0.05) and a common gain (1.0 here, no clipping). This is a **synthetic mixture**, not a real noisy recording. |

The supplied `06_speech_noise_0dB.wav` is a different mixture (0 dB, no hum, no lead-in), so it was **not** used. The task asks for the notebook's own example.

**Source attribution:** the speech comes from the OpenAI Whisper test clip [`tests/jfk.flac`](https://github.com/openai/whisper/blob/main/tests/jfk.flac), © 2022 OpenAI, MIT License (see `data/WHISPER_LICENSE.txt`), converted to 16 kHz mono by the course.

## 3. Settings
| Setting | Value |
| :--- | :--- |
| Sample rate | `FS = 16000` Hz |
| Method | `noisereduce.reduce_noise` (v3.0.3), `stationary=True`, all other arguments at their defaults |
| Noise estimate (fixed) | `y_noise = noisy[:FS//2]`, the 0.5 s noise-only lead-in |
| Compared parameter | `prop_decrease = 0.5` and `prop_decrease = 1.0` (the only change) |
| Metric | Lecture `reference_snr(clean, x) = 10·log10(Σclean² / Σ(clean − x)²)` on aligned, un-normalised signals |
| Extra measures | SNR on the speech interval (t ≥ 0.5 s), residual noise RMS in the lead-in, 50 Hz hum level, least-squares speech gain |

## 4. How to Run
```bash
cd Lecture07
pip install -r requirements.txt
jupyter notebook analysis.ipynb      # then: Kernel → Restart & Run All
```
The notebook is self-contained: it needs only `data/05_speech.wav` and runs in a few seconds on a CPU. All outputs are written to `results/`. It was executed with Python 3.13, numpy 2.5, scipy 1.18, librosa 1.0, noisereduce 3.0.3. The exact versions are printed in the first code cell.

## 5. Results
| Signal | Reference SNR (dB) | SNR, speech interval (dB) | Residual noise in lead-in | 50 Hz hum | Speech gain |
| :--- | :---: | :---: | :---: | :---: | :---: |
| Noisy input | 4.02 | 4.21 | 0 dB | 0 dB | 1.00 |
| Gate `prop_decrease = 0.5` | **7.37** | **7.47** | −6.2 dB | −8.5 dB | 0.73 |
| Gate `prop_decrease = 1.0` | 5.01 | 5.01 | **−29.1 dB** | **−25.1 dB** | 0.46 |

### Spectrograms
![Spectrograms](results/fig1_spectrograms.png)

### Average spectrum during speech
![Average spectrum](results/fig2_average_spectrum.png)

### Waveform detail (lead-in and first word)
![Waveform detail](results/fig3_waveform_detail.png)

### Contents of `results/`
| File | Content |
| :--- | :--- |
| `gate_0.5.wav`, `gate_1.0.wav` | **The two processed recordings** (16 kHz, 32-bit float WAV) |
| `noisy_input.wav`, `clean_reference.wav` | Input and reference used for the comparison |
| `snr_comparison.csv` | Results table |
| `fig1_spectrograms.png`, `fig2_average_spectrum.png`, `fig3_waveform_detail.png` | Main figures |

## 6. Main Conclusion
**`prop_decrease = 0.5` is the better setting for this example.** It raises the reference SNR from 4.02 dB to 7.37 dB (+3.35 dB) and keeps the speech natural, leaving a steady, quieter hiss. `prop_decrease = 1.0` removes much more noise (−29 dB in the pauses), but at 5 dB input SNR it also gates away weak speech components: the speech level drops to about half (gain 0.46), the voice sounds thinner, and "musical noise" bursts appear around words. Because the reference SNR counts lost speech as error, 1.0 scores only 5.01 dB. Stronger suppression did not give better speech quality.

## 7. Limitation
Reference SNR mixes residual noise and speech distortion into one number. It penalises a simple speech level drop as heavily as audible noise, and it does not measure perceived quality or intelligibility: the annoying musical noise of the 1.0 setting barely changes it. In addition, the test uses one synthetic clip with stationary white noise and a perfect noise-only estimate, which suits stationary gating better than real recordings would. The notebook (section 6) lists more limitations.

## 8. Use of AI Assistance
I used Claude (Anthropic) as support for this assignment. It helped me read the lecture notebook and reuse the cell 18 code, structure the analysis notebook, write the plotting and metric code, and draft the written explanations. I ran the notebook myself, checked the numbers and figures, listened to the processed recordings, and edited the listening observations and conclusions to match what I heard.
