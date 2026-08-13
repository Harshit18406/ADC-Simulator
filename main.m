%% ADC Performance Analyzer: Modeling, Quantization & Signal Quality Analysis
%
% This is the master script for the ADC Performance Analyzer simulation.
% Running this script executes the complete demonstration, runs all experiments,
% generates and saves all figures, and saves numerical tables.
%
% Developed as a portfolio project for an Analog Engineering Internship at Texas Instruments.
%
% Author: Antigravity AI Coding Assistant (Google DeepMind)
% Date: August 13, 2026

clear; close all; clc;

% Setup paths
project_root = fileparts(mfilename('fullpath'));
if isempty(project_root)
    project_root = pwd;
end
addpath(fullfile(project_root, 'src'));

fprintf('========================================================================\n');
fprintf('         ADC Performance Analyzer Simulation & Analysis System\n');
fprintf('========================================================================\n\n');

%% 1. Load Configurations
fprintf('Step 1: Loading default simulation configurations...\n');
cfg = config();
fprintf('   ADC Resolution:    %d bits\n', cfg.adc_bits);
fprintf('   Sampling Rate (fs): %g Hz\n', cfg.fs);
fprintf('   Signal Frequency:   %g Hz (Coherent: %g cycles in %d samples)\n', ...
    cfg.f_signal, cfg.f_signal * cfg.num_samples / cfg.fs, cfg.num_samples);
fprintf('   ADC Input Range:    [%g, %g] V\n\n', cfg.v_min, cfg.v_max);

%% 2. Generate Reference "Analog" Signal
fprintf('Step 2: Generating high-resolution analog reference signal...\n');
t_analog = 0 : 1/cfg.fs_analog : cfg.duration;
params = struct('amplitude', cfg.amplitude, 'f_signal', cfg.f_signal, ...
                'phase', cfg.phase, 'dc_offset', cfg.dc_offset, 'noise_level', cfg.noise_level);
x_analog = generateSignal(t_analog, 'sine', params);

%% 3. Sample Signal
fprintf('Step 3: Sampling continuous-time signal at ADC rate (fs)...\n');
[x_sampled, t_sampled] = sampleSignal(t_analog, x_analog, cfg.fs);

%% 4. Quantize Signal
fprintf('Step 4: Performing %d-bit quantization...\n', cfg.adc_bits);
[code, xq, err] = adcQuantize(x_sampled, cfg.adc_bits, cfg.v_min, cfg.v_max);

% Step size (LSB)
Delta = (cfg.v_max - cfg.v_min) / 2^cfg.adc_bits;

%% 5. Calculate Metrics, SNR & ENOB
fprintf('Step 5: Calculating time-domain and frequency-domain quality metrics...\n');
metrics = calculateMetrics(x_sampled, xq, err, Delta);
[snr_measured, snr_theoretical] = calculateSNR(x_sampled, err, cfg.adc_bits);
enob = calculateENOB(snr_measured);

fprintf('   --- DEFAULT RUN METRICS SUMMARY ---\n');
fprintf('   LSB Step Size:           %g mV\n', Delta * 1000);
fprintf('   Mean Squared Error:      %g V^2\n', metrics.MSE);
fprintf('   Root Mean Squared Error: %g mV\n', metrics.RMSE * 1000);
fprintf('   Max Absolute Error:      %g mV (Limit: \\pm%g mV)\n', ...
    metrics.max_abs_error * 1000, (Delta / 2) * 1000);
fprintf('   Is Error Bounded:        %s\n', char(double(metrics.is_bounded)*'Yes' + double(~metrics.is_bounded)*'No '));
fprintf('   Measured SNR:            %0.2f dB (Theoretical Ideal: %0.2f dB)\n', snr_measured, snr_theoretical);
fprintf('   Effective Bits (ENOB):   %0.2f bits (Nominal: %d bits)\n\n', enob, cfg.adc_bits);

%% 6. Perform Spectral Analysis (FFT)
fprintf('Step 6: Performing spectral analysis on quantized signal...\n');
[frequencies, magnitude, f_dominant] = calculateFFT(xq, cfg.fs);
fprintf('   Detected Fundamental Peak: %g Hz\n\n', f_dominant);

%% 7. Run Sweeps and Experiments
fprintf('Step 7: Running sweeping experiments...\n');

% A. Resolution Sweep (4 to 16 bits)
    fprintf('   [A] Sweeping ADC resolutions (4, 6, 8, 10, 12, 14, 16 bits)...\n');
    sweepResults = runResolutionSweep(x_sampled, cfg.v_min, cfg.v_max);
    results_sweep_file = fullfile(cfg.results_dir, 'resolution_sweep_results.csv');
    writetable(sweepResults, results_sweep_file);
    
    % B. Sampling Frequency Sweep & Aliasing
    fprintf('   [B] Running sampling frequency and aliasing experiments...\n');
    [samplingResults, aliasingResult] = runSamplingExperiment(cfg);
    results_samp_file = fullfile(cfg.results_dir, 'sampling_sweep_results.csv');
    writetable(samplingResults, results_samp_file);
    
    aliasing_summary = table([aliasingResult.f_signal], [aliasingResult.fs], ...
                             [aliasingResult.f_theory_aliased], [aliasingResult.f_measured_aliased], ...
        'VariableNames', {'Original_Freq_Hz', 'Sampling_Freq_Hz', 'Theoretical_Alias_Hz', 'Measured_Alias_Hz'});
    results_alias_file = fullfile(cfg.results_dir, 'aliasing_experiment_summary.csv');
    writetable(aliasing_summary, results_alias_file);
    
    % C. Noise Sweep
    fprintf('   [C] Running external noise impact experiment...\n');
    noiseResults = runNoiseExperiment(cfg);
    results_noise_file = fullfile(cfg.results_dir, 'noise_experiment_results.csv');
    writetable(noiseResults.sweepTable, results_noise_file);
    
    % D. Clipping Sweep
    fprintf('   [D] Running range clipping and harmonic distortion experiment...\n');
    clippingResult = runClippingExperiment(cfg);
    clipping_summary = table([clippingResult.amplitude], [clippingResult.snr], ...
                             [clippingResult.enob], [clippingResult.metrics.max_abs_error], ...
        'VariableNames', {'Input_Amplitude_V', 'SNR_dB', 'ENOB_bits', 'Max_Error_V'});
    results_clip_file = fullfile(cfg.results_dir, 'clipping_experiment_summary.csv');
    writetable(clipping_summary, results_clip_file);
    fprintf('   All experiment numerical results saved to the ''results/'' directory.\n\n');

%% 8. Generate and Save Figures
fprintf('Step 8: Generating and saving professional plots...\n');
plotResults(t_analog, x_analog, t_sampled, x_sampled, xq, err, Delta, ...
            frequencies, magnitude, sweepResults, aliasingResult, noiseResults, clippingResult, cfg);
fprintf('   All 11 figures saved to the ''figures/'' directory.\n\n');

fprintf('========================================================================\n');
fprintf('                MATLAB SIMULATION COMPLETED SUCCESSFULLY\n');
fprintf('========================================================================\n');
