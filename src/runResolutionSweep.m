function resultsTable = runResolutionSweep(x_sampled, v_min, v_max)
    % RUNRESOLUTIONSWEEP Runs the ADC resolution sweep experiment.
    %
    % Inputs:
    %   x_sampled    - Sampled input signal vector (V)
    %   v_min        - Minimum ADC input range (V)
    %   v_max        - Maximum ADC input range (V)
    %
    % Outputs:
    %   resultsTable - MATLAB Table containing metrics for each resolution
    
    bits_sweep = [4; 6; 8; 10; 12; 14; 16];
    num_runs = length(bits_sweep);
    
    % Preallocate vectors for metrics
    LSB_V = zeros(num_runs, 1);
    MSE = zeros(num_runs, 1);
    RMSE_V = zeros(num_runs, 1);
    SNR_dB = zeros(num_runs, 1);
    ENOB = zeros(num_runs, 1);
    Max_Error_V = zeros(num_runs, 1);
    Is_Bounded = false(num_runs, 1);
    
    for i = 1:num_runs
        N = bits_sweep(i);
        L = 2^N;
        Delta = (v_max - v_min) / L;
        
        % Quantize
        [~, xq, err] = adcQuantize(x_sampled, N, v_min, v_max);
        
        % Calculate metrics
        metrics = calculateMetrics(x_sampled, xq, err, Delta);
        [snr_meas, ~] = calculateSNR(x_sampled, err, N);
        enob_val = calculateENOB(snr_meas);
        
        % Populate
        LSB_V(i) = Delta;
        MSE(i) = metrics.MSE;
        RMSE_V(i) = metrics.RMSE;
        SNR_dB(i) = snr_meas;
        ENOB(i) = enob_val;
        Max_Error_V(i) = metrics.max_abs_error;
        Is_Bounded(i) = metrics.is_bounded;
    end
    
    % Create Table
    resultsTable = table(bits_sweep, LSB_V, MSE, RMSE_V, SNR_dB, ENOB, Max_Error_V, Is_Bounded, ...
        'VariableNames', {'Resolution_Bits', 'LSB_V', 'MSE', 'RMSE_V', 'SNR_dB', 'ENOB', 'Max_Error_V', 'Is_Bounded'});
end
