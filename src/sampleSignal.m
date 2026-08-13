function [x_sampled, t_sampled] = sampleSignal(t_analog, x_analog, fs)
    % SAMPLESIGNAL Simulates sampling of a continuous-time signal.
    %
    % Inputs:
    %   t_analog - Time vector of high-resolution analog signal (s)
    %   x_analog - Voltage values of high-resolution analog signal (V)
    %   fs       - ADC sampling frequency (Hz)
    %
    % Outputs:
    %   x_sampled - Sampled signal voltage values (V)
    %   t_sampled - Sampling time instances (s)
    
    % Define the target sample times
    duration = t_analog(end) - t_analog(1);
    % We sample starting from t = 0 to duration, matching the number of cycles
    t_sampled = 0 : 1/fs : (duration - 1e-12);
    
    % Determine the sampling step of the high-res analog signal
    dt_analog = mean(diff(t_analog));
    fs_analog = 1 / dt_analog;
    
    % Check if sampling frequency division is an integer factor
    ratio = fs_analog / fs;
    if abs(ratio - round(ratio)) < 1e-5
        % Exact integer downsampling (avoids interpolation noise)
        K = round(ratio);
        indices = 1:K:length(x_analog);
        
        % Match lengths
        num_target = length(t_sampled);
        if length(indices) > num_target
            indices = indices(1:num_target);
        elseif length(indices) < num_target
            t_sampled = t_sampled(1:length(indices));
        end
        
        x_sampled = x_analog(indices);
        t_sampled = t_analog(indices);
    else
        % Non-integer downsampling: use spline interpolation to sample
        % the continuous-time representation
        x_sampled = interp1(t_analog, x_analog, t_sampled, 'spline');
    end
end
