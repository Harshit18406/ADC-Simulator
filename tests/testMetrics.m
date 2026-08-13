function testMetrics()
    % TESTMETRICS Unit test for the metrics calculation module.
    
    % Dynamic path configuration
    current_dir = fileparts(mfilename('fullpath'));
    project_root = fileparts(current_dir);
    addpath(fullfile(project_root, 'src'));
    
    fprintf('Running testMetrics...\n');
    
    % Setup test vectors
    % Let Delta = 0.1 V
    Delta = 0.1;
    
    % Case 1: Unclipped errors (all within [-Delta/2, Delta/2])
    err_unclipped = [-0.04; 0.02; -0.01; 0.049; -0.05];
    x_unclipped = [0.1; 0.2; 0.3; 0.4; 0.5];
    xq_unclipped = x_unclipped - err_unclipped;
    
    metrics1 = calculateMetrics(x_unclipped, xq_unclipped, err_unclipped, Delta);
    
    expected_mse = mean(err_unclipped.^2);
    expected_rmse = sqrt(expected_mse);
    expected_mean_err = mean(err_unclipped);
    expected_max_abs_err = max(abs(err_unclipped));
    
    assert(abs(metrics1.MSE - expected_mse) < 1e-12, 'Test Case 1 Failed: MSE mismatch');
    assert(abs(metrics1.RMSE - expected_rmse) < 1e-12, 'Test Case 1 Failed: RMSE mismatch');
    assert(abs(metrics1.mean_error - expected_mean_err) < 1e-12, 'Test Case 1 Failed: Mean error mismatch');
    assert(abs(metrics1.max_abs_error - expected_max_abs_err) < 1e-12, 'Test Case 1 Failed: Max absolute error mismatch');
    assert(metrics1.is_bounded == true, 'Test Case 1 Failed: is_bounded should be true');
    
    % Case 2: Clipped errors (one value exceeds Delta/2)
    err_clipped = [-0.04; 0.02; -0.15; 0.049; -0.05]; % -0.15 exceeds -Delta/2 (-0.05)
    x_clipped = [0.1; 0.2; 0.8; 0.4; 0.5];
    xq_clipped = x_clipped - err_clipped;
    
    metrics2 = calculateMetrics(x_clipped, xq_clipped, err_clipped, Delta);
    assert(metrics2.is_bounded == false, 'Test Case 2 Failed: is_bounded should be false due to clipping');
    assert(abs(metrics2.max_abs_error - 0.15) < 1e-12, 'Test Case 2 Failed: Max absolute error check');
    
    fprintf('SUCCESS: testMetrics completed successfully.\n\n');
end
