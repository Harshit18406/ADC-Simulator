function [snr_measured, snr_theoretical] = calculateSNR(x, err, N)
    % CALCULATESNR Computes the signal-to-noise ratio from simulation results.
    %
    % Inputs:
    %   x              - Original sampled input signal (V)
    %   err            - Quantization error / noise vector (V)
    %   N              - Nominal number of bits of the ADC
    %
    % Outputs:
    %   snr_measured    - Measured SNR (dB) based on actual signal and noise powers
    %   snr_theoretical - Theoretical ideal SNR (dB) = 6.02 * N + 1.76
    
    % 1. Calculate AC Signal Power (variance of the input signal)
    % We use variance to remove any DC offset, since DC power is not part
    % of the AC signal of interest and should not artificially inflate the SNR.
    P_signal = mean((x - mean(x)).^2);
    
    % 2. Calculate Noise Power (variance of the error vector)
    % We remove the mean of the error to calculate the AC noise power,
    % which is standard in ADC testing (excluding DC bias from noise power).
    P_noise = mean((err - mean(err)).^2);
    
    % 3. Calculate SNR in dB
    if P_noise == 0
        snr_measured = Inf;
    else
        snr_measured = 10 * log10(P_signal / P_noise);
    end
    
    % 4. Calculate Theoretical Ideal SNR
    % Formula: SNR_ideal = 6.02 * N + 1.76 dB
    % This is derived from the statistical properties of a uniform quantizer
    % assuming a full-scale sinusoidal input and a uniform quantization noise PDF.
    snr_theoretical = 6.02 * N + 1.76;
end
