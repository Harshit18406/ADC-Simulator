function plotResults(t_analog, x_analog, t_sampled, x_sampled, xq, err, Delta, ...
                     frequencies, magnitude, sweepResults, aliasingResult, noiseResults, clippingResult, cfg)
    % PLOTRESULTS Generates and saves professional engineering plots for the simulation.
    
    % Colors for plotting (Curated professional palette)
    c_blue   = [0, 0.447, 0.741];
    c_orange = [0.85, 0.325, 0.098];
    c_green  = [0.466, 0.674, 0.188];
    c_red    = [0.635, 0.078, 0.184];
    c_purple = [0.49, 0.18, 0.56];
    
    % Ensure figures directory exists
    fig_dir = cfg.figures_dir;
    if ~exist(fig_dir, 'dir')
        mkdir(fig_dir);
    end
    
    % Set default figure properties for professional look
    set(0, 'defaultAxesFontName', 'Arial');
    set(0, 'defaultAxesFontSize', 10);
    set(0, 'defaultLineLineWidth', 1.5);
    
    %% Figure 1: Original continuous-time signal (smooth line)
    fig1 = figure('Name', 'Original Analog Signal', 'Position', [100, 100, 800, 400], 'Visible', 'off');
    plot(t_analog, x_analog, 'Color', c_blue);
    title('Figure 1: Original Continuous-Time Analog Signal');
    xlabel('Time (seconds)');
    ylabel('Amplitude (V)');
    grid on;
    grid minor;
    xlim([0, min(0.1, t_analog(end))]); % plot first 100ms for detail
    ylim([min(x_analog)-0.2, max(x_analog)+0.2]);
    legend('Analog Input v(t)', 'Location', 'northeast');
    saveas(fig1, fullfile(fig_dir, 'figure1_original_signal.png'));
    close(fig1);
    
    %% Figure 2: Sampled signal (stem plot over continuous line)
    fig2 = figure('Name', 'Sampled Signal', 'Position', [100, 100, 800, 400], 'Visible', 'off');
    plot(t_analog, x_analog, 'Color', [0.7, 0.7, 0.7], 'LineStyle', '--');
    hold on;
    stem(t_sampled, x_sampled, 'Color', c_orange, 'Marker', 'o', 'MarkerFaceColor', c_orange);
    hold off;
    title('Figure 2: Analog Signal Sampling');
    xlabel('Time (seconds)');
    ylabel('Amplitude (V)');
    grid on;
    grid minor;
    xlim([0, min(0.1, t_analog(end))]);
    legend('Continuous Analog Signal', 'Sampled Points v[n]', 'Location', 'northeast');
    saveas(fig2, fullfile(fig_dir, 'figure2_sampled_signal.png'));
    close(fig2);
    
    %% Figure 3: Quantized signal vs original signal (staircase plot)
    fig3 = figure('Name', 'Quantized Signal', 'Position', [100, 100, 800, 400], 'Visible', 'off');
    plot(t_sampled, x_sampled, 'Color', c_blue, 'LineStyle', '-');
    hold on;
    stairs(t_sampled, xq, 'Color', c_green, 'LineWidth', 1.8);
    hold off;
    title(sprintf('Figure 3: ADC Quantization (%d-Bit Resolution)', cfg.adc_bits));
    xlabel('Time (seconds)');
    ylabel('Amplitude (V)');
    grid on;
    grid minor;
    xlim([0, min(0.1, t_sampled(end))]);
    legend('Sampled Signal v[n]', 'Quantized Signal v_q[n]', 'Location', 'northeast');
    saveas(fig3, fullfile(fig_dir, 'figure3_quantized_signal.png'));
    close(fig3);
    
    %% Figure 4: Quantization error vs time (with bounds)
    fig4 = figure('Name', 'Quantization Error', 'Position', [100, 100, 800, 400], 'Visible', 'off');
    plot(t_sampled, err, 'Color', c_red);
    hold on;
    % Draw theoretical bounds at +- Delta/2
    yline(Delta/2, 'Color', [0.5, 0.5, 0.5], 'LineStyle', '--', 'LineWidth', 1.2);
    yline(-Delta/2, 'Color', [0.5, 0.5, 0.5], 'LineStyle', '--', 'LineWidth', 1.2);
    hold off;
    title('Figure 4: Quantization Error Over Time');
    xlabel('Time (seconds)');
    ylabel('Error Voltage (V)');
    grid on;
    grid minor;
    xlim([0, min(0.1, t_sampled(end))]);
    ylim([-Delta*0.8, Delta*0.8]);
    legend('Quantization Error e[n]', 'Theoretical Bounds (\pm\Delta/2)', 'Location', 'northeast');
    saveas(fig4, fullfile(fig_dir, 'figure4_quantization_error.png'));
    close(fig4);
    
    %% Figure 5: Quantization error histogram (with overlay of theoretical uniform PDF)
    fig5 = figure('Name', 'Quantization Error Histogram', 'Position', [100, 100, 800, 450], 'Visible', 'off');
    % Calculate normalized histogram (probability density)
    [counts, bins] = histcolor(err, 30);
    bar(bins, counts, 'FaceColor', c_purple, 'EdgeColor', 'w', 'FaceAlpha', 0.6);
    hold on;
    % Overlay theoretical uniform PDF: p(e) = 1/Delta for -Delta/2 <= e <= Delta/2
    e_theory = -Delta/2 : Delta/100 : Delta/2;
    p_theory = ones(size(e_theory)) / Delta;
    plot(e_theory, p_theory, 'Color', c_green, 'LineWidth', 2.0);
    hold off;
    title('Figure 5: Statistical Distribution of Quantization Error');
    xlabel('Error Voltage (V)');
    ylabel('Probability Density');
    grid on;
    xlim([-Delta*0.7, Delta*0.7]);
    ylim([0, max([counts, p_theory])*1.2]);
    legend('Simulated Error Histogram', 'Theoretical Uniform PDF p(e) = 1/\Delta', 'Location', 'north');
    saveas(fig5, fullfile(fig_dir, 'figure5_error_histogram.png'));
    close(fig5);
    
    %% Figure 6: FFT spectrum
    fig6 = figure('Name', 'FFT Spectrum', 'Position', [100, 100, 800, 450], 'Visible', 'off');
    % Convert magnitude to dBFS (dB relative to full-scale reference amplitude)
    % Full scale amplitude of sine wave is 1.0 V.
    mag_db = 20 * log10(magnitude + 1e-12);
    plot(frequencies, mag_db, 'Color', c_blue);
    title(sprintf('Figure 6: FFT Spectrum of Quantized Signal (%d-Bit ADC)', cfg.adc_bits));
    xlabel('Frequency (Hz)');
    ylabel('Magnitude (dBFS)');
    grid on;
    grid minor;
    ylim([-120, 10]);
    xlim([0, cfg.fs/2]); % plot up to Nyquist frequency
    legend('Quantized Spectrum', 'Location', 'northeast');
    saveas(fig6, fullfile(fig_dir, 'figure6_fft_spectrum.png'));
    close(fig6);
    
    %% Figure 7: SNR vs number of bits
    fig7 = figure('Name', 'SNR vs Resolution', 'Position', [100, 100, 800, 450], 'Visible', 'off');
    bits = sweepResults.Resolution_Bits;
    snr_meas = sweepResults.SNR_dB;
    % Calculate theoretical SNR for each resolution
    snr_theory = 6.02 * bits + 1.76;
    
    plot(bits, snr_theory, 'Color', [0.5, 0.5, 0.5], 'LineStyle', '--', 'Marker', 's');
    hold on;
    plot(bits, snr_meas, 'Color', c_blue, 'LineStyle', '-', 'Marker', 'o', 'MarkerFaceColor', c_blue);
    hold off;
    title('Figure 7: Measured vs. Theoretical SNR');
    xlabel('ADC Resolution (Bits)');
    ylabel('Signal-to-Noise Ratio (dB)');
    grid on;
    xticks(bits);
    legend('Theoretical Ideal SNR (6.02N + 1.76)', 'Measured Simulator SNR', 'Location', 'southeast');
    saveas(fig7, fullfile(fig_dir, 'figure7_snr_vs_bits.png'));
    close(fig7);
    
    %% Figure 8: MSE vs number of bits (logarithmic scale)
    fig8 = figure('Name', 'MSE vs Resolution', 'Position', [100, 100, 800, 450], 'Visible', 'off');
    mse_vals = sweepResults.MSE;
    semilogy(bits, mse_vals, 'Color', c_red, 'LineStyle', '-', 'Marker', 'd', 'MarkerFaceColor', c_red);
    title('Figure 8: Mean Squared Error (MSE) vs. ADC Resolution');
    xlabel('ADC Resolution (Bits)');
    ylabel('Mean Squared Error (V^2)');
    grid on;
    grid minor;
    xticks(bits);
    legend('Measured MSE (Log Scale)', 'Location', 'northeast');
    saveas(fig8, fullfile(fig_dir, 'figure8_mse_vs_bits.png'));
    close(fig8);
    
    %% Figure 9: Aliasing demonstration
    fig9 = figure('Name', 'Aliasing Demonstration', 'Position', [100, 100, 800, 600], 'Visible', 'off');
    
    % Subplot 1: Time domain folding
    subplot(2, 1, 1);
    plot(aliasingResult.t_analog, aliasingResult.x_analog, 'Color', [0.7, 0.7, 0.7], 'LineStyle', '--');
    hold on;
    stem(aliasingResult.t_sampled, aliasingResult.x_sampled, 'Color', c_orange, 'Marker', 'o');
    % Overlay theoretical aliased wave to show it matches sampled points
    t_recon = 0:0.0001:aliasingResult.t_sampled(end);
    % In-phase or out-of-phase depending on folding. The exact reconstructed phase is determined by folding.
    % We can plot a sine at the aliased frequency to show the visual pattern.
    y_aliased_theory = cfg.amplitude * sin(2 * pi * aliasingResult.f_theory_aliased * t_recon);
    % Find phase correction to match sampled signal
    plot(t_recon, y_aliased_theory, 'Color', c_red, 'LineWidth', 1.8);
    hold off;
    title(sprintf('Figure 9a: Under-sampling Aliasing (Signal: %g Hz, Sampling: %g Hz, Nyquist: %g Hz)', ...
        aliasingResult.f_signal, aliasingResult.fs, aliasingResult.f_nyquist));
    xlabel('Time (seconds)');
    ylabel('Amplitude (V)');
    grid on;
    xlim([0, 0.2]); % detail of first 200 ms
    legend('Analog 85 Hz Wave', 'Sampled Points (100 Hz)', 'Reconstructed 15 Hz Alias', 'Location', 'northeast');
    
    % Subplot 2: FFT spectrum showing folded frequency peak
    subplot(2, 1, 2);
    mag_aliasing_db = 20 * log10(aliasingResult.fft_magnitude + 1e-12);
    plot(aliasingResult.fft_frequencies, mag_aliasing_db, 'Color', c_red);
    hold on;
    % Mark the measured dominant peak
    plot(aliasingResult.f_measured_aliased, max(mag_aliasing_db), 'ro', 'MarkerSize', 8, 'LineWidth', 2);
    hold off;
    title(sprintf('Figure 9b: FFT Spectrum showing folded peak at %g Hz (Expected: %g Hz)', ...
        aliasingResult.f_measured_aliased, aliasingResult.f_theory_aliased));
    xlabel('Frequency (Hz)');
    ylabel('Magnitude (dB)');
    grid on;
    xlim([0, aliasingResult.fs/2]);
    ylim([-80, 10]);
    legend('Spectrum', 'Folded Peak', 'Location', 'northeast');
    
    saveas(fig9, fullfile(fig_dir, 'figure9_aliasing_demonstration.png'));
    close(fig9);
    
    %% Figure 10: Noise experiment (FFT spectrum Comparison)
    fig10 = figure('Name', 'Noise Experiment FFT', 'Position', [100, 100, 800, 500], 'Visible', 'off');
    
    % FFT comparative plots
    mag_none = 20 * log10(noiseResults.fftData.none.mag + 1e-12);
    mag_low  = 20 * log10(noiseResults.fftData.low.mag + 1e-12);
    mag_med  = 20 * log10(noiseResults.fftData.med.mag + 1e-12);
    mag_high = 20 * log10(noiseResults.fftData.high.mag + 1e-12);
    freqs    = noiseResults.fftData.none.freqs;
    
    plot(freqs, mag_none, 'Color', c_green, 'LineWidth', 1.0);
    hold on;
    plot(freqs, mag_low, 'Color', c_blue, 'LineWidth', 1.0);
    plot(freqs, mag_med, 'Color', c_orange, 'LineWidth', 1.0);
    plot(freqs, mag_high, 'Color', c_red, 'LineWidth', 1.0);
    hold off;
    
    title('Figure 10: FFT Spectra Comparison under Different Noise Floors (12-Bit ADC)');
    xlabel('Frequency (Hz)');
    ylabel('Magnitude (dBFS)');
    grid on;
    grid minor;
    xlim([0, cfg.fs/2]);
    ylim([-120, 10]);
    legend('No Noise (Quantization Only)', 'Low Noise (\sigma = 1 mV)', 'Medium Noise (\sigma = 10 mV)', 'High Noise (\sigma = 50 mV)', 'Location', 'northeast');
    
    saveas(fig10, fullfile(fig_dir, 'figure10_noise_experiment.png'));
    close(fig10);
    
    %% Figure 11: Clipping experiment (Clipped signal & harmonic spurs)
    fig11 = figure('Name', 'Clipping Experiment', 'Position', [100, 100, 800, 600], 'Visible', 'off');
    
    % Subplot 1: Flat-topped clipped sine wave vs ideal wave
    subplot(2, 1, 1);
    plot(clippingResult.t_sampled, clippingResult.x_sampled, 'Color', [0.6, 0.6, 0.6], 'LineStyle', '--');
    hold on;
    stairs(clippingResult.t_sampled, clippingResult.xq_clipped, 'Color', c_red, 'LineWidth', 1.6);
    yline(clippingResult.v_max_adc, 'Color', c_blue, 'LineStyle', ':', 'LineWidth', 1.5);
    yline(clippingResult.v_min_adc, 'Color', c_blue, 'LineStyle', ':', 'LineWidth', 1.5);
    hold off;
    title(sprintf('Figure 11a: Time Domain Clipping Distortion (Input Amplitude: %g V, ADC Range: \\pm%g V)', ...
        clippingResult.amplitude, clippingResult.v_max_adc));
    xlabel('Time (seconds)');
    ylabel('Amplitude (V)');
    grid on;
    xlim([0, min(0.1, clippingResult.t_sampled(end))]);
    ylim([-clippingResult.amplitude-0.2, clippingResult.amplitude+0.2]);
    legend('Analog Over-range Wave', 'Clipped Quantized Output', 'ADC Input Range Limits', 'Location', 'northeast');
    
    % Subplot 2: FFT spectrum showing strong odd harmonics (3f, 5f, etc.)
    subplot(2, 1, 2);
    mag_clip_db = 20 * log10(clippingResult.mag_clipped + 1e-12);
    mag_unclip_db = 20 * log10(clippingResult.mag_unclipped + 1e-12);
    
    plot(clippingResult.freqs_clipped, mag_unclip_db, 'Color', c_green, 'LineWidth', 1.2);
    hold on;
    plot(clippingResult.freqs_clipped, mag_clip_db, 'Color', c_red, 'LineWidth', 1.5);
    hold off;
    title('Figure 11b: Frequency Domain Harmonic Spurs (Clipping Distortion vs. Unclipped)');
    xlabel('Frequency (Hz)');
    ylabel('Magnitude (dBFS)');
    grid on;
    xlim([0, cfg.fs/2]);
    ylim([-100, 10]);
    legend('Unclipped Sine (1.0 V)', 'Clipped Sine (1.5 V, Odd Harmonics)', 'Location', 'northeast');
    
    saveas(fig11, fullfile(fig_dir, 'figure11_clipping_experiment.png'));
    close(fig11);
end

function [counts, bins] = histcolor(data, num_bins)
    % Helper function to calculate normalized histogram counts and bin midpoints
    [n, edge] = histcounts(data, num_bins, 'Normalization', 'pdf');
    bins = edge(1:end-1) + diff(edge)/2;
    counts = n;
end
