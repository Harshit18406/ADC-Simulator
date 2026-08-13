function testADCQuantization()
    % TESTADCQUANTIZATION Unit test for the ADC Quantizer module.
    
    % Dynamic path configuration
    current_dir = fileparts(mfilename('fullpath'));
    project_root = fileparts(current_dir);
    addpath(fullfile(project_root, 'src'));
    
    fprintf('Running testADCQuantization...\n');
    
    % Test Parameters
    N = 8;
    Vmin = -1.0;
    Vmax = 1.0;
    L = 2^N; % 256 levels
    Delta = (Vmax - Vmin) / L; % 2 / 256 = 0.0078125 V
    
    % Test Case 1: Mid-point values (should map exactly to interval centers)
    % A value at Vmin + 0.5 * Delta should map to code 0
    val1 = Vmin + 0.5 * Delta;
    [code1, xq1, err1] = adcQuantize(val1, N, Vmin, Vmax);
    assert(code1 == 0, 'Test Case 1 Failed: Code mismatch');
    assert(abs(xq1 - val1) < 1e-12, 'Test Case 1 Failed: Reconstructed voltage mismatch');
    assert(abs(err1) < 1e-12, 'Test Case 1 Failed: Error mismatch');
    
    % Test Case 2: Code boundaries
    % An input exactly at Vmin should yield code 0, xq = Vmin + 0.5 * Delta, and error = -0.5 * Delta
    [code2, xq2, err2] = adcQuantize(Vmin, N, Vmin, Vmax);
    assert(code2 == 0, 'Test Case 2 Failed: Code mismatch');
    assert(abs(xq2 - (Vmin + 0.5 * Delta)) < 1e-12, 'Test Case 2 Failed: Reconstructed voltage');
    assert(abs(err2 - (-0.5 * Delta)) < 1e-12, 'Test Case 2 Failed: Error calculation');
    
    % Test Case 3: Clipping behavior (positive over-range)
    % An input of 1.5 V (where Vmax is 1.0 V) should clip to 1.0 V, giving code L-1 (255)
    [code3, xq3, err3] = adcQuantize(1.5, N, Vmin, Vmax);
    assert(code3 == L - 1, 'Test Case 3 Failed: Code mismatch under clipping');
    assert(abs(xq3 - (Vmax - 0.5 * Delta)) < 1e-12, 'Test Case 3 Failed: Reconstructed voltage under clipping');
    assert(abs(err3 - (1.5 - xq3)) < 1e-12, 'Test Case 3 Failed: Error under clipping');
    
    % Test Case 4: Clipping behavior (negative over-range)
    % An input of -1.5 V (where Vmin is -1.0 V) should clip to -1.0 V, giving code 0
    [code4, xq4, err4] = adcQuantize(-1.5, N, Vmin, Vmax);
    assert(code4 == 0, 'Test Case 4 Failed: Code mismatch under clipping');
    assert(abs(xq4 - (Vmin + 0.5 * Delta)) < 1e-12, 'Test Case 4 Failed: Reconstructed voltage under clipping');
    assert(abs(err4 - (-1.5 - xq4)) < 1e-12, 'Test Case 4 Failed: Error under clipping');
    
    fprintf('SUCCESS: testADCQuantization completed successfully.\n\n');
end
