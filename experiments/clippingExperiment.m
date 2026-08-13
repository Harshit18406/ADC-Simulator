% STANDALONE EXPERIMENT: ADC Amplitude Clipping
%
% This script runs the clipping experiment, showing how exceeding the ADC range
% results in signal clipping (flat-topping) in the time domain, which causes severe
% non-linear distortion (odd-order harmonics) in the frequency domain.

% Dynamic path configuration
current_dir = fileparts(mfilename('fullpath'));
project_root = fileparts(current_dir);
addpath(fullfile(project_root, 'src'));
addpath(project_root);

% Load configurations
cfg = config();

fprintf('=== Starting Clipping Experiment ===\n');
clippingResult = runClippingExperiment(cfg);

% Display results
fprintf('ADC Input Range: [%g, %g] V\n', clippingResult.v_min_adc, clippingResult.v_max_adc);
fprintf('Input Signal Amplitude: %g V (exceeds range!)\n', clippingResult.amplitude);
fprintf('Measured SNR with clipping: %g dB\n', clippingResult.snr);
fprintf('Measured ENOB with clipping: %g bits (Normal nominal resolution: 10 bits)\n', clippingResult.enob);
fprintf('Maximum Absolute Error: %g V (Theoretical bounds for non-clipped was \\pm%g V)\n', ...
    clippingResult.metrics.max_abs_error, clippingResult.Delta / 2);

% Save clipping metrics
clipping_summary = table([clippingResult.amplitude], [clippingResult.snr], ...
                         [clippingResult.enob], [clippingResult.metrics.max_abs_error], ...
    'VariableNames', {'Input_Amplitude_V', 'SNR_dB', 'ENOB_bits', 'Max_Error_V'});
results_file = fullfile(cfg.results_dir, 'clipping_experiment_summary.csv');
writetable(clipping_summary, results_file);
fprintf('Clipping summary saved to: %s\n\n', results_file);
