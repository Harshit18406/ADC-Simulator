function enob = calculateENOB(snr_measured)
    % CALCULATEENOB Computes the Effective Number of Bits from measured SNR.
    %
    % Inputs:
    %   snr_measured - Measured signal-to-noise ratio (dB)
    %
    % Outputs:
    %   enob         - Effective Number of Bits (bits)
    
    % standard IEEE formula: ENOB = (SNR - 1.76) / 6.02
    enob = (snr_measured - 1.76) / 6.02;
end
