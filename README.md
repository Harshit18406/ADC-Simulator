# ADC Performance Analyzer: Modeling, Quantization & Signal Quality Analysis

[![MATLAB](https://img.shields.io/badge/MATLAB-R2026a-blue.svg)](https://www.mathworks.com/products/matlab.html)
[![Engineering Portfolio](https://img.shields.io/badge/TI%20Internship-Portfolio%20Project-red.svg)](https://www.ti.com)

A mathematically rigorous, modular MATLAB simulation framework designed to model, analyze, and visualize the performance of Analog-to-Digital Converters (ADCs). This project serves as an engineering portfolio project for the **Analog/Mixed-Signal Design Engineering Internship** at Texas Instruments.

This tool is a behavioral simulator that models the complete signal chain: continuous-time signal generation, uniform sampling, amplitude range clipping, $N$-bit uniform quantization, time-domain error analysis, and FFT-based frequency-domain characterization.

---

## 1. System Architecture & Project Structure

The project is structured modularly to follow professional engineering practices, separating the mathematical core, standalone experiment runners, test suites, and documentation.

```
d:\adc-simulator/
├── README.md                           # This documentation
├── main.m                              # Master execution script (runs all experiments)
├── config.m                            # Global simulation & path configurations
│
├── src/                                # Core simulation modules
│   ├── generateSignal.m                # reproducible signal source generator
│   ├── sampleSignal.m                  # Sampling and downsampling module
│   ├── adcQuantize.m                   # N-bit uniform quantizer (mid-rise, with clipping)
│   ├── calculateMetrics.m              # Time-domain error metrics (MSE, RMSE, bounds)
│   ├── calculateSNR.m                  # Power-based SNR (measured vs. theoretical)
│   ├── calculateENOB.m                 # Effective Number of Bits calculator
│   ├── calculateFFT.m                  # Spectral analysis using FFT
│   ├── runResolutionSweep.m            # Sweeper for ADC bit resolution (4 to 16 bits)
│   ├── runSamplingExperiment.m         # Sweeper for sampling rates and aliasing
│   ├── runNoiseExperiment.m            # Investigates external noise vs. ADC resolution
│   ├── runClippingExperiment.m         # Models range clipping and harmonic distortion
│   └── plotResults.m                   # Publication-quality plotting engine
│
├── experiments/                        # Standalone experiment entry points
│   ├── resolutionSweep.m               # Run resolution sweep only
│   ├── samplingExperiment.m            # Run sampling rate & aliasing only
│   ├── noiseExperiment.m               # Run noise floor experiment only
│   └── clippingExperiment.m            # Run clipping distortion only
│
├── results/                            # Saved simulation data (CSV files)
│   ├── resolution_sweep_results.csv
│   ├── sampling_sweep_results.csv
│   ├── aliasing_experiment_summary.csv
│   ├── noise_experiment_results.csv
│   └── clipping_experiment_summary.csv
│
├── figures/                            # Exported high-quality plots (PNG files)
│
└── tests/                              # Verification test suites
    ├── testADCQuantization.m           # Tests quantization mathematical bounds
    ├── testMetrics.m                   # Tests time-domain metrics
    └── testFFT.m                       # Tests FFT frequency peak detection
```

---

## 2. Core Engineering Concepts & Mathematical Equations

Every block of the simulator is implemented transparently, allowing full traceability from mathematical principles to numerical outputs.

### A. Nyquist-Shannon Sampling Theorem
To reconstruct a band-limited continuous-time signal $x_c(t)$ with a maximum frequency component $f_{\max}$ without loss of information, it must be sampled at a rate $f_s$ satisfying:
$$f_s > 2 f_{\max}$$
The frequency $f_N = f_s / 2$ is known as the **Nyquist Frequency**. If $f_{\text{signal}} > f_N$, the signal frequency folds back into the first Nyquist zone ($[0, f_N]$). The observed folded (aliased) frequency is calculated as:
$$f_{\text{aliased}} = \left| f_{\text{signal}} - f_s \cdot \operatorname{round}\left( \frac{f_{\text{signal}}}{f_s} \right) \right|$$

### B. Quantization Step Size (LSB)
An $N$-bit converter represents the input voltage range $[V_{\min}, V_{\max}]$ using $L = 2^N$ discrete levels. The voltage step size corresponding to the Least Significant Bit (LSB), denoted as $\Delta$, is defined as:
$$\Delta = \frac{V_{\max} - V_{\min}}{2^N}$$

### C. Quantization Process and Reconstructed Voltage
A uniform quantizer clips the input voltage $v$ to the ADC range and maps it to a digital code $D \in [0, 2^N - 1]$ using a mid-rise configuration:
$$v_{\text{clipped}} = \min(V_{\max}, \max(V_{\min}, v))$$
$$D = \min\left(2^N - 1, \max\left(0, \operatorname{floor}\left( \frac{v_{\text{clipped}} - V_{\min}}{\Delta} \right)\right)\right)$$
The quantized voltage is reconstructed at the midpoint of each code bin:
$$v_q = V_{\min} + (D + 0.5) \Delta$$
The quantization error is:
$$e = v - v_q$$
For an unclipped signal, the quantization error is strictly bounded by:
$$-\frac{\Delta}{2} \le e \le \frac{\Delta}{2}$$

### D. Time-Domain Quality Metrics
- **Mean Squared Error (MSE)** measures average quantization noise power:
$$\text{MSE} = \frac{1}{M} \sum_{n=1}^M e^2[n]$$
- **Root Mean Squared Error (RMSE)** represents the noise in volts:
$$\text{RMSE} = \sqrt{\text{MSE}}$$
- **Maximum Absolute Error** evaluates the peak deviation:
$$E_{\max} = \max(|e[n]|)$$

### E. Signal-to-Noise Ratio (SNR)
- **Measured SNR**: Calculated directly from simulated signal and noise arrays. DC offsets are removed from both components:
$$\text{SNR}_{\text{measured}} = 10 \log_{10}\left( \frac{P_{\text{signal}}}{P_{\text{noise}}} \right)$$
$$P_{\text{signal}} = \frac{1}{M} \sum_{n=1}^M (x[n] - \bar{x})^2$$
$$P_{\text{noise}} = \frac{1}{M} \sum_{n=1}^M (e[n] - \bar{e})^2$$
- **Theoretical SNR (Ideal ADC)**: Assuming a full-scale sinusoidal input (amplitude $A = V_{\text{ref}}$) and that the quantization error is a uniformly distributed white noise process:
$$\text{SNR}_{\text{theoretical}} = 6.02 N + 1.76 \text{ dB}$$
If the input signal amplitude $A$ is smaller than the full-scale limit $V_{\text{ref}}$, the SNR decreases by the power back-off:
$$\text{Back-off (dB)} = 10 \log_{10}\left( \frac{P_{\text{signal}}}{P_{\text{full-scale}}} \right) = 20 \log_{10}\left( \frac{A}{V_{\text{ref}}} \right)$$
$$\text{SNR}_{\text{theoretical, backed-off}} = 6.02 N + 1.76 + 20 \log_{10}\left( \frac{A}{V_{\text{ref}}} \right) \text{ dB}$$

### F. Effective Number of Bits (ENOB)
ENOB represents the resolution of an ideal ADC that would produce the same SNR as the measured system:
$$\text{ENOB} = \frac{\text{SNR}_{\text{measured}} - 1.76}{6.02}$$

---

## 3. Coherent Sampling for Spectral Purity
When characterizing an ADC using the Fast Fourier Transform (FFT), spectral leakage occurs if the input signal does not have an integer number of cycles within the sample record. To obtain mathematically pure spectra without resorting to windowing functions (which smear spectral bins), the simulation parameters enforce the **Coherent Sampling Condition**:
$$\frac{f_{\text{signal}}}{f_s} = \frac{J}{M}$$
Where:
- $M = 1024$ (number of samples, a power of 2 for FFT efficiency)
- $f_s = 1024 \text{ Hz}$ (sampling frequency)
- $J = 31$ (number of cycles, a prime number to avoid harmonic overlap)
- $f_{\text{signal}} = J \cdot f_s / M = 31 \text{ Hz}$ (input frequency)

---

## 4. Key Experimental Results & Engineering Interpretation

The simulator was run using the parameters defined above. All results are from the actual simulation runs.

### Experiment 1: Resolution Sweep (4 to 16 Bits)
We swept the ADC nominal resolution from 4 to 16 bits with a clean $31 \text{ Hz}$ sine wave of amplitude $A = 1.0 \text{ V}$ and ADC range of $[-1.2, 1.2] \text{ V}$ ($V_{\text{ref}} = 1.2 \text{ V}$).

**Simulation Output Table (`results/resolution_sweep_results.csv`):**

| Resolution (Bits) | LSB (V) | MSE ($V^2$) | RMSE (V) | Measured SNR (dB) | ENOB (Bits) | Max Absolute Error (V) | Bounded ($\pm \Delta/2$)? |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **4** | 0.150000 | $1.62 \times 10^{-3}$ | 0.040284 | 24.89 | 3.84 | 0.075000 | Yes (1) |
| **6** | 0.037500 | $1.09 \times 10^{-4}$ | 0.010463 | 36.60 | 5.79 | 0.018750 | Yes (1) |
| **8** | 0.009375 | $7.08 \times 10^{-6}$ | 0.002661 | 48.49 | 7.76 | 0.004687 | Yes (1) |
| **10** | 0.002344 | $4.37 \times 10^{-7}$ | 0.000661 | 60.58 | 9.77 | 0.001172 | Yes (1) |
| **12** | 0.000586 | $2.70 \times 10^{-8}$ | 0.000164 | 72.67 | 11.78 | 0.000293 | Yes (1) |
| **14** | 0.000146 | $1.78 \times 10^{-9}$ | 0.000042 | 84.49 | 13.74 | 0.000073 | Yes (1) |
| **16** | 0.000037 | $1.10 \times 10^{-10}$ | 0.000010 | 96.59 | 15.75 | 0.000018 | Yes (1) |

#### Engineering Interpretation:
1. **Error Bounding**: The quantization error is verified to be strictly bounded within $[-\Delta/2, \Delta/2]$ for all cases (`Is_Bounded = 1`).
2. **Back-Off Correction Verification**: The ideal 10-bit SNR is $6.02 \times 10 + 1.76 = 61.96 \text{ dB}$. Our simulation measured $60.58 \text{ dB}$ (a difference of $1.38 \text{ dB}$).
   - The signal amplitude is $1.0 \text{ V}$ and the ADC range is $[-1.2, 1.2] \text{ V}$ (FS range is $2.4 \text{ V}$, meaning $V_{\text{ref}} = 1.2 \text{ V}$).
   - The input back-off is: $20 \log_{10}(1.0 / 1.2) = -1.58 \text{ dB}$.
   - The backed-off theoretical SNR is: $61.96 - 1.58 = 60.38 \text{ dB}$.
   - The measured SNR of $60.58 \text{ dB}$ matches this backed-off theoretical limit to within $0.2 \text{ dB}$, confirming the mathematical correctness of our simulator.

---

### Experiment 2: Sampling Frequency & Nyquist Phenomena
We tested various sampling rates with a fixed $31 \text{ Hz}$ sine wave of amplitude $1.0 \text{ V}$ and a 10-bit ADC.

**Simulation Output Table (`results/sampling_sweep_results.csv`):**

| Sampling Factor | Sampling Frequency ($f_s$) | Measured RMSE (V) | Measured SNR (dB) |
| :--- | :--- | :--- | :--- |
| **1.2** | 37.2 Hz | 0.000685 | 60.22 |
| **1.5** | 46.5 Hz | 0.000684 | 60.34 |
| **2.0** | 62.0 Hz | 0.001172 | **-221.32** (Signal Vanishes!) |
| **4.0** | 124.0 Hz | 0.000873 | 58.17 |
| **10.0** | 310.0 Hz | 0.000797 | 58.96 |

#### The Nyquist Zero-Crossing Phenomenon ($f_s = 2 f$):
When sampling at *exactly* the Nyquist rate ($f_s = 2 f_{\text{signal}} = 62 \text{ Hz}$) with zero phase offset, the sampling instances occur precisely at the zero-crossings of the sine wave:
$$x[n] = \sin\left(2\pi \cdot 31 \cdot \frac{n}{62}\right) = \sin(\pi n) = 0 \quad \forall n$$
Since the sampled signal is a constant $0 \text{ V}$, its AC power is $0 \text{ V}^2$. The ADC quantizes this to the midpoint of the zero bin ($1.17 \text{ mV}$ reconstructed), resulting in a constant quantization error. Because the AC power of the sampled signal is zero, the measured SNR drops to $-\infty$ (computed numerically as $-221.32 \text{ dB}$). This demonstrates why practical systems must sample at a rate strictly greater than $2 f_{\max}$ ($f_s > 2 f_{\max}$) or utilize anti-aliasing filters to prevent signal attenuation.

#### Verification of Aliasing:
An under-sampled signal with $f_{\text{signal}} = 85 \text{ Hz}$ was sampled at $f_s = 100 \text{ Hz}$ (Nyquist limit: $50 \text{ Hz}$).
- **Theoretical Folding**: $f_{\text{aliased}} = |85 - 100 \cdot 1| = 15 \text{ Hz}$.
- **FFT Measurement**: The dominant peak in the reconstructed spectrum was detected at exactly **$15 \text{ Hz}$**, matching the theoretical foldback frequency.

---

### Experiment 3: Noise Floor vs. ADC Resolution
We injected Gaussian white noise into a $31 \text{ Hz}$ signal and measured the overall SNR of 8, 12, and 16-bit ADCs.

**Simulation Output Table (`results/noise_experiment_results.csv`):**

| Noise Level | Noise Std Dev ($\sigma_n$) | ADC Bits | Measured SNR (dB) | System ENOB (Bits) | Dominant Noise Source |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **None** | 0.00 V | 8 / 12 / 16 | 48.49 / 72.67 / 96.59 | 7.76 / 11.78 / 15.75 | Quantization Noise |
| **Low** | 1.00 mV | 8 / 12 / 16 | 47.98 / 56.93 / 57.06 | 7.68 / 9.16 / 9.19 | Mixed (8-bit) / Ext. Noise (12/16-bit) |
| **Medium** | 10.00 mV | 8 / 12 / 16 | 36.75 / 37.06 / 37.06 | 5.81 / 5.86 / 5.86 | External Noise Floor |
| **High** | 50.00 mV | 8 / 12 / 16 | 23.06 / **23.08** / **23.08** | 3.54 / **3.54** / **3.54** | External Noise Floor |

#### Engineering Highlight:
At high noise levels ($\sigma_n = 50 \text{ mV}$), the measured system SNR is clamped at $\approx 23 \text{ dB}$ and the effective resolution is stuck at **$3.54 \text{ bits}$**, regardless of whether an 8, 12, or 16-bit ADC is used.
This demonstrates that **increasing ADC resolution provides no system-level benefit when the external noise floor (sensor noise, thermal noise, or front-end amplifier noise) dominates**. An analog designer must prioritize noise-reduction techniques (such as low-noise amplifiers, filtering, or shielding) rather than over-specifying a high-resolution ADC, which would only digitize noise and add component cost.

---

### Experiment 4: Amplitude Clipping and Harmonic Distortion
We applied a $1.5 \text{ V}$ amplitude sine wave to a 10-bit ADC configured with a range of $[-1.0, 1.0] \text{ V}$.

**Simulation Output Table (`results/clipping_experiment_summary.csv`):**

- **Input Amplitude**: $1.5 \text{ V}$ (Exceeds ADC range limits of $\pm 1.0 \text{ V}$)
- **Measured SNR**: **$12.03 \text{ dB}$** (Normal 10-bit ideal SNR is $\approx 60.58 \text{ dB}$)
- **Measured ENOB**: **$1.71 \text{ bits}$** (Dropped from 10 bits!)
- **Max Absolute Error**: **$0.501 \text{ V}$** (Limit for non-clipped is $\Delta/2 \approx 0.98 \text{ mV}$)

#### Engineering Interpretation:
Clipping flat-tops the signal, which represents severe non-linear distortion. In the frequency domain, this creates strong **odd-order harmonic spurs** ($3f, 5f, 7f, \dots$, i.e., $93 \text{ Hz}, 155 \text{ Hz}, 217 \text{ Hz}$). This distortion power spills across the spectrum, raising the noise floor and dropping the ENOB to $1.71$ bits. Increasing the ADC resolution to 16 bits cannot repair this; the designer must introduce an automatic gain control (AGC) or adjust the analog scaling path before the ADC.

---

## 5. Visualizations

Here are the plots generated by the simulator:

### Time-Domain Sampling & Quantization

| Figure 1: Original Analog Signal | Figure 2: Sampling Process | Figure 3: Quantized Staircase |
| :---: | :---: | :---: |
| ![Original Signal](figures/figure1_original_signal.png) | ![Sampled Signal](figures/figure2_sampled_signal.png) | ![Quantized Signal](figures/figure3_quantized_signal.png) |

---

### Quantization Error Statistics & Spectrum

| Figure 4: Quantization Error vs. Time | Figure 5: Error Distribution vs. Theory | Figure 6: FFT Magnitude Spectrum |
| :---: | :---: | :---: |
| ![Quantization Error](figures/figure4_quantization_error.png) | ![Error Histogram](figures/figure5_error_histogram.png) | ![FFT Spectrum](figures/figure6_fft_spectrum.png) |

---

### Resolution Sweeps

| Figure 7: Measured vs. Theoretical SNR | Figure 8: MSE vs. Resolution |
| :---: | :---: |
| ![SNR vs. Bits](figures/figure7_snr_vs_bits.png) | ![MSE vs. Bits](figures/figure8_mse_vs_bits.png) |

---

### Experiments (Aliasing, Noise, Clipping)

| Figure 9: Under-sampling & Aliasing | Figure 10: Noise Floors Comparison | Figure 11: Range Clipping & Harmonics |
| :---: | :---: | :---: |
| ![Aliasing](figures/figure9_aliasing_demonstration.png) | ![Noise Comparison](figures/figure10_noise_experiment.png) | ![Clipping Distortion](figures/figure11_clipping_experiment.png) |

---

## 6. How to Run the Simulator

1. Open MATLAB (R2026a or newer recommended, but compatible with any version).
2. Set the working directory to the project root:
   ```matlab
   cd('d:\adc-simulator')
   ```
3. Run the unit tests to verify the mathematical models:
   ```matlab
   addpath('tests');
   addpath('src');
   testADCQuantization();
   testMetrics();
   testFFT();
   ```
4. Run the master script to run all simulations and save plots:
   ```matlab
   main
   ```
5. You can also run individual standalone experiments in the `experiments/` folder. For example, to run the noise floor analysis:
   ```matlab
   run('experiments/noiseExperiment.m')
   ```

---

## 7. Model Limitations
- **No Non-linearities modeled**: This simulator assumes an ideal uniform quantizer and does not model Integral Non-Linearity (INL) or Differential Non-Linearity (DNL).
- **No Aperture Jitter**: The sampling instants are assumed to be perfectly periodic without clock phase noise.
- **No Circuit Noise**: Thermal noise ($kTC$) or comparator offsets are not modeled at the transistor level; only behavioral noise injection is supported.

---

## 8. Future Work
- Add a **SAR ADC behavioral model** featuring comparator noise, DAC capacitor mismatches, and search-step timing.
- Implement **INL/DNL analysis** using histogram testing (code density test).
- Include **DAC Reconstruction modeling** using zero-order hold (ZOH) and analog reconstruction filtering.
