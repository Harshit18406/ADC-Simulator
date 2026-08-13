% STANDALONE EXPERIMENT: External Noise vs. ADC Resolution
%
% This script runs the simulation with configured Gaussian noise levels (none, low, 
% medium, high) and sweeps across multiple resolutions (8, 12, 16 bits). It shows
% how external noise limits total system SNR and restricts the usefulness of high bits.

% Dynamic path configuration
current_dir = fileparts(mfilename('fullpath'));
project_root = fileparts(current_dir);
addpath(fullfile(project_root, 'src'));
addpath(project_root);

% Load configurations
cfg = config();

fprintf('=== Starting External Noise Experiment ===\n');
noiseResults = runNoiseExperiment(cfg);

% Display results
disp(noiseResults.sweepTable);

% Save sweep results
results_file = fullfile(cfg.results_dir, 'noise_experiment_results.csv');
writetable(noiseResults.sweepTable, results_file);
fprintf('Noise experiment results saved to: %s\n\n', results_file);

% Display specific TI interview highlight
fprintf('=== TI Internship Interview Discussion Point ===\n');
fprintf('Looking at the "High Noise" floor (sigma = 50 mV):\n');
disp(noiseResults.fixedNoiseTable);
fprintf('Notice that at high noise levels, increasing the ADC resolution from 8 to 16 bits\n');
fprintf('DOES NOT significantly improve the system SNR or ENOB. This is because the external\n');
fprintf('noise dominates the quantization noise. In practical terms, money spent on a 16-bit\n');
fprintf('ADC is wasted if the front-end amplifier or sensor noise floor is at 50 mV!\n\n');
