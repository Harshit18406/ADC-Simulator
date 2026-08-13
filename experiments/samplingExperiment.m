% STANDALONE EXPERIMENT: Sampling Frequencies and Aliasing
%
% This script runs the sampling frequency sweep (1.2f to 10f) and the under-sampling
% aliasing experiment. It demonstrates the Nyquist-Shannon sampling theorem in action.

% Dynamic path configuration
current_dir = fileparts(mfilename('fullpath'));
project_root = fileparts(current_dir);
addpath(fullfile(project_root, 'src'));
addpath(project_root);

% Load configurations
cfg = config();

fprintf('=== Starting Sampling Frequency Sweep ===\n');
[samplingResults, aliasingResult] = runSamplingExperiment(cfg);

% Display sweep results
disp(samplingResults);

% Save sweep results
results_file = fullfile(cfg.results_dir, 'sampling_sweep_results.csv');
writetable(samplingResults, results_file);
fprintf('Sweep results saved to: %s\n\n', results_file);

% Display aliasing results
fprintf('=== Starting Aliasing Demonstration ===\n');
fprintf('Analog Input Frequency: %g Hz\n', aliasingResult.f_signal);
fprintf('Sampling Frequency:     %g Hz (Nyquist limit: %g Hz)\n', ...
    aliasingResult.fs, aliasingResult.f_nyquist);
fprintf('Theoretical Folded Frequency: %g Hz\n', aliasingResult.f_theory_aliased);
fprintf('FFT Measured Peak Frequency:  %g Hz\n', aliasingResult.f_measured_aliased);

if abs(aliasingResult.f_theory_aliased - aliasingResult.f_measured_aliased) < 1e-5
    fprintf('SUCCESS: Theoretical alias frequency matches FFT measurement!\n\n');
else
    fprintf('WARNING: Discrepancy between theoretical and measured alias frequency!\n\n');
end

% Save aliasing summary
aliasing_summary = table([aliasingResult.f_signal], [aliasingResult.fs], ...
                         [aliasingResult.f_theory_aliased], [aliasingResult.f_measured_aliased], ...
    'VariableNames', {'Original_Freq_Hz', 'Sampling_Freq_Hz', 'Theoretical_Alias_Hz', 'Measured_Alias_Hz'});
summary_file = fullfile(cfg.results_dir, 'aliasing_experiment_summary.csv');
writetable(aliasing_summary, summary_file);
