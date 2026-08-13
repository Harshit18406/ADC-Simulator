function noiseResults = runNoiseExperiment(cfg)
    % RUNNOISEEXPERIMENT Investigates the impact of external noise on ADC SNR and ENOB.
    %
    % Inputs:
    %   cfg - Simulation configuration structure
    %
    % Outputs:
    %   noiseResults - Struct containing:
    %                  .sweepTable   - Detailed table of noise vs bits vs SNR/ENOB
    %                  .fixedNoiseTable - Table showing how resolution changes SNR at high noise
    %                  .fftData      - Spectra of a 12-bit ADC under different noise levels
    
    noise_stds = [0.0; 0.001; 0.01; 0.05]; % None, Low, Medium, High noise
    noise_labels = {'None'; 'Low'; 'Medium'; 'High'};
    resolutions = [8; 12; 16];
    
    num_noises = length(noise_stds);
    num_res = length(resolutions);
    
    % Vectors to build table
    Noise_Label = {};
    Noise_Std_V = [];
    ADC_Bits = [];
    Measured_SNR_dB = [];
    ENOB = [];
    
    % Data structure to save spectra for Figure 10
    fftData = struct();
    
    % Time vector
    t_analog = 0 : 1/cfg.fs_analog : cfg.duration;
    
    for i = 1:num_noises
        std_val = noise_stds(i);
        label = noise_labels{i};
        
        % Generate analog signal with noise
        params = struct('amplitude', cfg.amplitude, 'f_signal', cfg.f_signal, ...
                        'phase', cfg.phase, 'dc_offset', cfg.dc_offset, 'noise_level', std_val);
        x_analog = generateSignal(t_analog, 'noisy_sine', params);
        
        % Sample
        [x_sampled, t_sampled] = sampleSignal(t_analog, x_analog, cfg.fs);
        
        % Run FFT on the sampled input signal (before ADC) to observe input noise floor
        [freqs_in, mag_in, ~] = calculateFFT(x_sampled, cfg.fs);
        
        % Store FFT data for a 12-bit ADC configuration to plot
        [~, xq_12, err_12] = adcQuantize(x_sampled, 12, cfg.v_min, cfg.v_max);
        [freqs_out, mag_out, ~] = calculateFFT(xq_12, cfg.fs);
        
        if std_val == 0.0
            fftData.none.freqs = freqs_out;
            fftData.none.mag = mag_out;
            fftData.none.x_sampled = x_sampled;
            fftData.none.xq = xq_12;
        elseif std_val == 0.001
            fftData.low.freqs = freqs_out;
            fftData.low.mag = mag_out;
        elseif std_val == 0.01
            fftData.med.freqs = freqs_out;
            fftData.med.mag = mag_out;
        elseif std_val == 0.05
            fftData.high.freqs = freqs_out;
            fftData.high.mag = mag_out;
        end
        
        for j = 1:num_res
            N = resolutions(j);
            L = 2^N;
            Delta = (cfg.v_max - cfg.v_min) / L;
            
            % Quantize
            [~, xq, err] = adcQuantize(x_sampled, N, cfg.v_min, cfg.v_max);
            
            % Calculate SNR and ENOB
            % Noise power is computed using the difference between the quantized output
            % and the original CLEAN input signal (without noise) to represent the combined
            % impact of ADC quantization noise and external noise.
            % Clean reference:
            params_clean = params;
            params_clean.noise_level = 0.0;
            x_analog_clean = generateSignal(t_analog, 'sine', params_clean);
            [x_sampled_clean, ~] = sampleSignal(t_analog, x_analog_clean, cfg.fs);
            
            total_err = x_sampled_clean - xq;
            [snr_meas, ~] = calculateSNR(x_sampled_clean, total_err, N);
            enob_val = calculateENOB(snr_meas);
            
            Noise_Label = [Noise_Label; {label}];
            Noise_Std_V = [Noise_Std_V; std_val];
            ADC_Bits = [ADC_Bits; N];
            Measured_SNR_dB = [Measured_SNR_dB; snr_meas];
            ENOB = [ENOB; enob_val];
        end
    end
    
    % Assemble results table
    noiseResults.sweepTable = table(Noise_Label, Noise_Std_V, ADC_Bits, Measured_SNR_dB, ENOB, ...
        'VariableNames', {'Noise_Level', 'Noise_Std_V', 'ADC_Bits', 'Measured_SNR_dB', 'ENOB'});
    
    % Extract table for high noise level to show independence of resolution
    idx_high_noise = strcmp(noiseResults.sweepTable.Noise_Level, 'High');
    noiseResults.fixedNoiseTable = noiseResults.sweepTable(idx_high_noise, :);
    
    noiseResults.fftData = fftData;
end
