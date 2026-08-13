function [code, xq, err] = adcQuantize(x, N, Vmin, Vmax)
    % ADCQUANTIZE Simulates an N-bit uniform ADC with clipping.
    %
    % Inputs:
    %   x    - Input sampled analog signal vector (V)
    %   N    - Number of ADC bits (resolution)
    %   Vmin - Minimum ADC input voltage range (V)
    %   Vmax - Maximum ADC input voltage range (V)
    %
    % Outputs:
    %   code - Quantized digital code vector (0 to 2^N - 1)
    %   xq   - Reconstructed quantized analog voltage vector (V)
    %   err  - Quantization error (x - xq)
    
    % 1. Determine number of quantization levels and step size (LSB)
    L = 2^N;
    Delta = (Vmax - Vmin) / L;
    
    % 2. Clip the input signal to the ADC input range [Vmin, Vmax]
    % Any value exceeding these limits will experience clipping distortion.
    x_clipped = min(Vmax, max(Vmin, x));
    
    % 3. Quantize the clipped voltage into levels
    % Using floor divides the input range into L equal intervals.
    % E.g., for interval k: [Vmin + k*Delta, Vmin + (k+1)*Delta),
    % floor maps the signal to the integer k.
    code = floor((x_clipped - Vmin) / Delta);
    
    % Bound the digital code to [0, L - 1] to handle the upper limit (x_clipped = Vmax)
    code = min(L - 1, max(0, code));
    
    % 4. Reconstruct the quantized voltage at the midpoint of each interval
    % This represents a standard mid-rise uniform quantizer, which ensures
    % the quantization error for an unclipped signal is bounded by [-Delta/2, Delta/2].
    xq = Vmin + (code + 0.5) * Delta;
    
    % 5. Calculate quantization error
    % Critical engineering detail: Use the original unclipped signal 'x' to capture
    % the impact of clipping distortion on the error.
    err = x - xq;
end
