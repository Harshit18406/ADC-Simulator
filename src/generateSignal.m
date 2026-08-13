function x = generateSignal(t, type, params)
    % GENERATESIGNAL Generates various analog input signals.
    %
    % Inputs:
    %   t      - Vector of time instances (s)
    %   type   - String specifying the signal type:
    %            'sine', 'square', 'multitone', or 'noisy_sine'
    %   params - Struct containing signal parameters:
    %            .amplitude, .f_signal, .phase, .dc_offset, .noise_level
    %
    % Outputs:
    %   x      - Generated signal voltage vector (V)
    
    % Set seed for reproducibility of noise
    rng(42);
    
    switch lower(type)
        case 'sine'
            x = params.amplitude * sin(2 * pi * params.f_signal * t + params.phase) + params.dc_offset;
            
        case 'square'
            % Manual square wave generation (no Signal Processing Toolbox required)
            x = params.amplitude * sign(sin(2 * pi * params.f_signal * t + params.phase)) + params.dc_offset;
            
        case 'multitone'
            % Fundamental + odd harmonics (specifically 3rd and 5th harmonics)
            % to simulate a non-harmonic multitone, we use f1 = f_signal, f2 = 2.5 * f_signal, f3 = 4.2 * f_signal
            f1 = params.f_signal;
            f2 = 2.5 * params.f_signal;
            f3 = 4.2 * params.f_signal;
            
            % Curated amplitudes that sum to params.amplitude
            a1 = 0.5 * params.amplitude;
            a2 = 0.3 * params.amplitude;
            a3 = 0.2 * params.amplitude;
            
            x1 = a1 * sin(2 * pi * f1 * t + params.phase);
            x2 = a2 * sin(2 * pi * f2 * t + params.phase + pi/4);
            x3 = a3 * sin(2 * pi * f3 * t + params.phase - pi/3);
            
            x = x1 + x2 + x3 + params.dc_offset;
            
        case 'noisy_sine'
            x_clean = params.amplitude * sin(2 * pi * params.f_signal * t + params.phase) + params.dc_offset;
            % Gaussian random noise with specified standard deviation
            noise = params.noise_level * randn(size(t));
            x = x_clean + noise;
            
        otherwise
            error('Unknown signal type: %s. Supported types: sine, square, multitone, noisy_sine.', type);
    end
end
