function testFFT()
    % TESTFFT Unit test for the FFT spectral analysis module.
    
    % Dynamic path configuration
    current_dir = fileparts(mfilename('fullpath'));
    project_root = fileparts(current_dir);
    addpath(fullfile(project_root, 'src'));
    
    fprintf('Running testFFT...\n');
    
    % Test Parameters
    fs = 1000;          % Sampling frequency (Hz)
    f_input = 50;       % Input signal frequency (Hz)
    M = 1000;           % Number of samples (1 second duration)
    t = (0:M-1) / fs;   % Time vector
    
    % Generate a clean sine wave at 50 Hz
    x = sin(2 * pi * f_input * t);
    
    % Run FFT
    [frequencies, magnitude, f_dominant] = calculateFFT(x, fs);
    
    % Verify outputs
    % 1. Check size of frequency axis and magnitude vector
    expected_len = floor(M / 2) + 1;
    assert(length(frequencies) == expected_len, 'Test Case Failed: Frequency axis length mismatch');
    assert(length(magnitude) == expected_len, 'Test Case Failed: Magnitude spectrum length mismatch');
    
    % 2. Check frequency resolution (df = fs / M = 1 Hz)
    df = frequencies(2) - frequencies(1);
    assert(abs(df - 1) < 1e-12, 'Test Case Failed: Frequency resolution mismatch');
    
    % 3. Check dominant frequency detection (should be exactly f_input)
    assert(abs(f_dominant - f_input) < 1e-5, sprintf('Test Case Failed: Detected dominant frequency was %g Hz, expected %g Hz', f_dominant, f_input));
    
    fprintf('SUCCESS: testFFT completed successfully.\n\n');
end
