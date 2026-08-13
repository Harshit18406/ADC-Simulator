function [samplingResults, aliasingResult] = runSamplingExperiment(cfg)
    % RUNSAMPLINGEXPERIMENT Runs experiments on sampling rates and aliasing.
    %
    % Inputs:
    %   cfg - Simulation configuration structure
    %
    % Outputs:
    %   samplingResults - Table showing the effect of fs on representation quality
    %   aliasingResult  - Structure containing the aliasing experiment data
    
    % --- Part 1: Sampling Rate Sweep ---
    % Test factor relation: fs = factor * f_signal
    fs_factors = [1.2; 1.5; 2.0; 4.0; 10.0];
    num_factors = length(fs_factors);
    
    Sampling_Frequency_Hz = zeros(num_factors, 1);
    RMSE_V = zeros(num_factors, 1);
    SNR_dB = zeros(num_factors, 1);
    
    % We use a fixed 10-bit ADC for this comparison
    N = 10;
    
    for i = 1:num_factors
        factor = fs_factors(i);
        fs_test = factor * cfg.f_signal;
        Sampling_Frequency_Hz(i) = fs_test;
        
        % Generate analog signal
        t_analog = 0 : 1/cfg.fs_analog : cfg.duration;
        params = struct('amplitude', cfg.amplitude, 'f_signal', cfg.f_signal, ...
                        'phase', cfg.phase, 'dc_offset', cfg.dc_offset, 'noise_level', 0.0);
        x_analog = generateSignal(t_analog, 'sine', params);
        
        % Sample signal
        [x_sampled, t_sampled] = sampleSignal(t_analog, x_analog, fs_test);
        
        % Quantize
        [~, xq, err] = adcQuantize(x_sampled, N, cfg.v_min, cfg.v_max);
        
        % Calculate metrics
        metrics = calculateMetrics(x_sampled, xq, err, (cfg.v_max - cfg.v_min)/2^N);
        [snr_meas, ~] = calculateSNR(x_sampled, err, N);
        
        RMSE_V(i) = metrics.RMSE;
        SNR_dB(i) = snr_meas;
    end
    
    samplingResults = table(fs_factors, Sampling_Frequency_Hz, RMSE_V, SNR_dB, ...
        'VariableNames', {'Sampling_Factor', 'Sampling_Frequency_Hz', 'RMSE_V', 'SNR_dB'});
    
    % --- Part 2: Explicit Aliasing Experiment ---
    % Choose f_signal such that f_signal > fs / 2 (under-sampled)
    % Let fs = 100 Hz (Nyquist limit is 50 Hz)
    % Let f_signal = 85 Hz (which is > 50 Hz)
    aliasing_fs = 100.0;
    aliasing_f_signal = 85.0;
    aliasing_duration = 1.0; % 1s duration gives 100 samples
    
    % Compute high-resolution analog signal
    fs_analog_high = 100 * aliasing_fs; % 10 kHz
    t_analog_aliasing = 0 : 1/fs_analog_high : aliasing_duration;
    
    params_aliasing = struct('amplitude', cfg.amplitude, 'f_signal', aliasing_f_signal, ...
                             'phase', cfg.phase, 'dc_offset', cfg.dc_offset, 'noise_level', 0.0);
    x_analog_aliasing = generateSignal(t_analog_aliasing, 'sine', params_aliasing);
    
    % Sample under-sampled signal
    [x_sampled_aliasing, t_sampled_aliasing] = sampleSignal(t_analog_aliasing, x_analog_aliasing, aliasing_fs);
    
    % Compute folding frequency theoretically:
    % f_aliased = | f_signal - fs * round(f_signal / fs) |
    f_theory_aliased = abs(aliasing_f_signal - aliasing_fs * round(aliasing_f_signal / aliasing_fs));
    
    % Run FFT to find the observed dominant frequency
    [frequencies, magnitude, f_measured_aliased] = calculateFFT(x_sampled_aliasing, aliasing_fs);
    
    % Package results
    aliasingResult = struct();
    aliasingResult.f_signal = aliasing_f_signal;
    aliasingResult.fs = aliasing_fs;
    aliasingResult.f_nyquist = aliasing_fs / 2;
    aliasingResult.f_theory_aliased = f_theory_aliased;
    aliasingResult.f_measured_aliased = f_measured_aliased;
    aliasingResult.t_analog = t_analog_aliasing;
    aliasingResult.x_analog = x_analog_aliasing;
    aliasingResult.t_sampled = t_sampled_aliasing;
    aliasingResult.x_sampled = x_sampled_aliasing;
    aliasingResult.fft_frequencies = frequencies;
    aliasingResult.fft_magnitude = magnitude;
end
