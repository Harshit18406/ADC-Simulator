% STANDALONE EXPERIMENT: ADC Resolution Sweep
%
% This script runs the ADC resolution sweep experiment, demonstrating how LSB size,
% MSE, and SNR change with the nominal number of bits (4 to 16 bits).

% Dynamic path configuration (ensures script runs from anywhere)
current_dir = fileparts(mfilename('fullpath'));
project_root = fileparts(current_dir);
addpath(fullfile(project_root, 'src'));
addpath(project_root);

% Load configurations
cfg = config();

% Generate analog reference signal
t_analog = 0 : 1/cfg.fs_analog : cfg.duration;
params = struct('amplitude', cfg.amplitude, 'f_signal', cfg.f_signal, ...
                'phase', cfg.phase, 'dc_offset', cfg.dc_offset, 'noise_level', 0.0);
x_analog = generateSignal(t_analog, 'sine', params);

% Sample signal
[x_sampled, t_sampled] = sampleSignal(t_analog, x_analog, cfg.fs);

% Run sweep
fprintf('=== Starting ADC Resolution Sweep ===\n');
sweepTable = runResolutionSweep(x_sampled, cfg.v_min, cfg.v_max);

% Display results
disp(sweepTable);

% Save results
results_file = fullfile(cfg.results_dir, 'resolution_sweep_results.csv');
writetable(sweepTable, results_file);
fprintf('Results saved to: %s\n\n', results_file);
