function metrics = calculateMetrics(x, xq, err, Delta)
    % CALCULATEMETRICS Calculates time-domain error metrics for the quantization.
    %
    % Inputs:
    %   x     - Original sampled input signal (V)
    %   xq    - Reconstructed quantized signal (V)
    %   err   - Quantization error vector (x - xq)
    %   Delta - Quantization step size / LSB (V)
    %
    % Outputs:
    %   metrics - Struct containing:
    %             .MSE           - Mean Squared Error
    %             .RMSE          - Root Mean Squared Error (V)
    %             .mean_error    - Mean error value (V)
    %             .max_abs_error - Maximum absolute error value (V)
    %             .is_bounded    - Logical flag indicating if the error of
    %                              unclipped samples is within [-Delta/2, Delta/2]
    
    % Basic error calculations
    metrics.MSE = mean(err.^2);
    metrics.RMSE = sqrt(metrics.MSE);
    metrics.mean_error = mean(err);
    metrics.max_abs_error = max(abs(err));
    
    % Identify unclipped samples (assuming the signal is unclipped if inside the reconstruction boundaries)
    % A more robust check uses the range from Vmin + Delta/2 to Vmax - Delta/2.
    % We assume the ADC boundaries are calculated based on the signal range.
    % Let's find samples where the original signal was within the ADC range:
    % Vmin is Vmax - L * Delta. Let's recalculate Vmin/Vmax from xq or pass them.
    % Alternatively, since Delta is passed, we can find if x is strictly between Vmin and Vmax.
    % Since xq is within [Vmin + 0.5*Delta, Vmax - 0.5*Delta], we can estimate Vmin and Vmax:
    Vmin_est = min(xq) - 0.5 * Delta;
    Vmax_est = max(xq) + 0.5 * Delta;
    
    % Unclipped indices (allow a tiny numerical buffer)
    unclipped_idx = (x > (Vmin_est + 1e-9)) & (x < (Vmax_est - 1e-9));
    
    if any(unclipped_idx)
        max_unclipped_err = max(abs(err(unclipped_idx)));
        % Error is bounded by Delta/2 + small tolerance for floating point
        metrics.is_bounded = (max_unclipped_err <= (Delta / 2 + 1e-9));
    else
        % If all samples are clipped, is_bounded is false
        metrics.is_bounded = false;
    end
end
