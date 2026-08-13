function [frequencies, magnitude, f_dominant] = calculateFFT(x, fs)
    % CALCULATEFFT Performs spectral analysis on a sampled signal using the FFT.
    %
    % Inputs:
    %   x           - Sampled signal vector (V)
    %   fs          - Sampling frequency (Hz)
    %
    % Outputs:
    %   frequencies - Frequency axis vector for single-sided spectrum (Hz)
    %   magnitude   - Single-sided magnitude spectrum (V or normalized)
    %   f_dominant  - Detected dominant frequency in the spectrum (Hz)
    
    M = length(x);
    
    % 1. Compute Fast Fourier Transform
    X = fft(x);
    
    % 2. Calculate two-sided magnitude spectrum, normalizing by number of samples
    P2 = abs(X / M);
    
    % 3. Convert to single-sided spectrum
    % The amplitude of the DC component and the Nyquist frequency (if present) are unchanged,
    % while other frequency components are summed from positive and negative frequencies (multiplied by 2)
    half_len = floor(M / 2) + 1;
    P1 = P2(1:half_len);
    P1(2:end-1) = 2 * P1(2:end-1);
    
    magnitude = P1;
    
    % 4. Generate frequency axis
    frequencies = (0:(half_len - 1)) * fs / M;
    
    % 5. Identify dominant frequency
    % Exclude the DC offset (index 1) to find the primary signal component
    if length(magnitude) > 1
        [~, max_idx] = max(magnitude(2:end));
        % Adjust index because we sliced off the first element
        f_dominant = frequencies(max_idx + 1);
    else
        f_dominant = frequencies(1);
    end
end
