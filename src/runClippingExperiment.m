function clippingResult = runClippingExperiment(cfg)
    % RUNCLIPPINGEXPERIMENT Simulates ADC clipping and analyzes harmonic distortion.
    %
    % Inputs:
    %   cfg - Simulation configuration structure
    %
    % Outputs:
    %   clippingResult - Structure containing the clipping experiment data
    
    % Use a fixed 10-bit ADC for analysis
    N = 10;
    
    % Set ADC range to [-1.0, 1.0] V
    v_min_adc = -1.0;
    v_max_adc = 1.0;
    
    % Generate input signal that exceeds the range (amplitude = 1.5 V)
    clipping_amplitude = 1.5; 
    
    % Time vector
    t_analog = 0 : 1/cfg.fs_analog : cfg.duration;
    
    params_clipped = struct('amplitude', clipping_amplitude, 'f_signal', cfg.f_signal, ...
                            'phase', cfg.phase, 'dc_offset', cfg.dc_offset, 'noise_level', 0.0);
    x_analog_clipped = generateSignal(t_analog, 'sine', params_clipped);
    
    % Sample
    [x_sampled_clipped, t_sampled] = sampleSignal(t_analog, x_analog_clipped, cfg.fs);
    
    % Run ADC Quantization (this will clip the values outside [-1.0, 1.0])
    [~, xq_clipped, err_clipped] = adcQuantize(x_sampled_clipped, N, v_min_adc, v_max_adc);
    
    % Calculate step size (LSB)
    Delta = (v_max_adc - v_min_adc) / 2^N;
    
    % Calculate time-domain metrics
    metrics_clipped = calculateMetrics(x_sampled_clipped, xq_clipped, err_clipped, Delta);
    
    % Calculate SNR and ENOB
    [snr_clipped, ~] = calculateSNR(x_sampled_clipped, err_clipped, N);
    enob_clipped = calculateENOB(snr_clipped);
    
    % Perform FFT on clipped quantized signal
    [freqs_clipped, mag_clipped, ~] = calculateFFT(xq_clipped, cfg.fs);
    
    % For comparison, run a simulation with an unclipped signal (amplitude = 1.0 V)
    params_unclipped = params_clipped;
    params_unclipped.amplitude = 1.0;
    x_analog_unclipped = generateSignal(t_analog, 'sine', params_unclipped);
    [x_sampled_unclipped, ~] = sampleSignal(t_analog, x_analog_unclipped, cfg.fs);
    [~, xq_unclipped, err_unclipped] = adcQuantize(x_sampled_unclipped, N, v_min_adc, v_max_adc);
    [freqs_unclipped, mag_unclipped, ~] = calculateFFT(xq_unclipped, cfg.fs);
    
    % Package output
    clippingResult = struct();
    clippingResult.v_min_adc = v_min_adc;
    clippingResult.v_max_adc = v_max_adc;
    clippingResult.amplitude = clipping_amplitude;
    clippingResult.t_sampled = t_sampled;
    clippingResult.x_sampled = x_sampled_clipped;
    clippingResult.xq_clipped = xq_clipped;
    clippingResult.err_clipped = err_clipped;
    clippingResult.metrics = metrics_clipped;
    clippingResult.snr = snr_clipped;
    clippingResult.enob = enob_clipped;
    clippingResult.freqs_clipped = freqs_clipped;
    clippingResult.mag_clipped = mag_clipped;
    clippingResult.freqs_unclipped = freqs_unclipped;
    clippingResult.mag_unclipped = mag_unclipped;
    clippingResult.Delta = Delta;
end
