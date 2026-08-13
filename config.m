function cfg = config()
    % CONFIG Returns default configuration parameters for the ADC Performance Analyzer.
    % This file allows the user to easily change the default settings of the simulation.
    
    cfg = struct();
    
    % --- Signal Parameters ---
    cfg.amplitude = 1.0;          % Amplitude of the input signal (V)
    cfg.f_signal = 31.0;          % Frequency of the input signal (Hz)
    cfg.phase = 0.0;              % Phase offset (radians)
    cfg.dc_offset = 0.0;          % DC offset (V)
    cfg.noise_level = 0.0;        % Standard deviation of input noise (V) (0 = clean)
    
    % --- Sampling Parameters ---
    cfg.fs = 1024;                % ADC sampling frequency (Hz)
    cfg.num_samples = 1024;       % Number of samples for analysis (power of 2 for FFT)
    cfg.duration = cfg.num_samples / cfg.fs; % Total duration of signal (s)
    
    % High-resolution "analog" signal sampling rate
    % Must be a large multiple of fs to model continuous time
    cfg.fs_analog = 100 * cfg.fs; 
    
    % --- ADC Parameters ---
    cfg.adc_bits = 10;            % Nominal ADC resolution (bits)
    cfg.v_min = -1.2;             % Minimum input range of the ADC (V)
    cfg.v_max = 1.2;              % Maximum input range of the ADC (V)
    
    % --- Directory Settings ---
    project_root = fileparts(mfilename('fullpath'));
    if isempty(project_root)
        project_root = pwd;
    end
    cfg.results_dir = fullfile(project_root, 'results');
    cfg.figures_dir = fullfile(project_root, 'figures');
    
    % Create directories if they do not exist
    if ~exist(cfg.results_dir, 'dir')
        mkdir(cfg.results_dir);
    end
    if ~exist(cfg.figures_dir, 'dir')
        mkdir(cfg.figures_dir);
    end
end
