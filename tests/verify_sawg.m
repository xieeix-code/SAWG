function report = verify_sawg()
% VERIFY_SAWG  Standalone verification suite for core SAWG and initialization.
%
%   Run from repository root:
%     run(fullfile('tests', 'verify_sawg.m'))
%
%   Checks:
%     1. Path resolution (no shadowing of SAWG or initialization).
%     2. initialization.m with scalar and heterogeneous row-vector bounds
%        (dimensions, bounds, exact match, RNG stream state).
%     3. SAWG on scalar bounds (finiteness, bounds, curve monotonicity,
%        objective re-evaluation match, and seeded determinism).
%     4. SAWG on heterogeneous 1-by-dim row-vector bounds.
%     5. Minimal demo() execution check.
%
%   Log written to outputs/verify_sawg_log.txt (ignored by Git).

    thisDir = fileparts(mfilename('fullpath'));
    rootDir = fileparts(thisDir);
    algDir = fullfile(rootDir, 'algorithms');
    outDir = fullfile(rootDir, 'outputs');
    if ~isfolder(outDir), mkdir(outDir); end

    logFile = fullfile(outDir, 'verify_sawg_log.txt');
    fid = fopen(logFile, 'w', 'n', 'UTF-8');
    if fid == -1
        error('SAWG:LogOpenFailed', 'Cannot open log file: %s', logFile);
    end
    cleanupLog = onCleanup(@() fclose(fid)); %#ok<NASGU>

    passed = true;
    failures = {};

    function logMsg(fmt, varargin)
        msg = sprintf(fmt, varargin{:});
        fprintf('%s\n', msg);
        fprintf(fid, '%s\n', msg);
    end

    function check(cond, label)
        if cond
            logMsg('[PASS] %s', label);
        else
            passed = false;
            failures{end+1} = label; %#ok<AGROW>
            logMsg('[FAIL] %s', label);
        end
    end

    try
        addpath(rootDir, '-begin');
        setup();

        logMsg('=== SAWG Core Verification ===');
        logMsg('Timestamp      : %s', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
        logMsg('MATLAB version : %s', version);
        logMsg('Platform       : %s', computer);
        logMsg('Stats Toolbox  : license=%d, random=%s', ...
            license('test', 'Statistics_Toolbox'), which('random'));

        % 1. Path resolution
        sawgPaths = which('SAWG', '-all');
        initPaths = which('initialization', '-all');
        check(~isempty(sawgPaths) && strcmpi(sawgPaths{1}, fullfile(algDir, 'SAWG.m')), ...
            'SAWG resolves to repository algorithms/SAWG.m');
        check(~isempty(initPaths) && strcmpi(initPaths{1}, fullfile(algDir, 'initialization.m')), ...
            'initialization resolves to repository algorithms/initialization.m');

        % 2. initialization.m checks (scalar & vector bounds)
        seed = 42; N = 30; dim = 10;
        lbS = -5; ubS = 5;
        rng(seed, 'twister');
        Xs = initialization(N, dim, ubS, lbS);
        stS = rng;

        rng(seed, 'twister');
        XsRef = rand(N, dim) .* (ubS - lbS) + lbS;
        stSRef = rng;

        check(isequal(size(Xs), [N, dim]) && all(isfinite(Xs(:))) && ...
              all(Xs(:) >= lbS) && all(Xs(:) <= ubS), ...
            'initialization scalar bounds: shape, finiteness, range');
        check(max(abs(Xs(:) - XsRef(:))) == 0 && isequal(stS, stSRef), ...
            'initialization scalar bounds: exact values and RNG state');

        lbV = -(1:dim);
        ubV = 2 * (1:dim);
        rng(seed, 'twister');
        Xv = initialization(N, dim, ubV, lbV);
        stV = rng;

        rng(seed, 'twister');
        XvRef = zeros(N, dim);
        for d = 1:dim
            XvRef(:, d) = rand(N, 1) .* (ubV(d) - lbV(d)) + lbV(d);
        end
        stVRef = rng;

        check(isequal(size(Xv), [N, dim]) && all(isfinite(Xv(:))) && ...
              all(all(Xv >= lbV)) && all(all(Xv <= ubV)), ...
            'initialization vector bounds: shape, finiteness, range');
        check(max(abs(Xv(:) - XvRef(:))) == 0 && isequal(stV, stVRef), ...
            'initialization vector bounds: exact values and RNG state');

        % 3. SAWG scalar bounds + determinism
        T = 50;
        fobj = @(x) 1 + sum(x .^ 2);
        rng(seed, 'twister');
        [fb1, pb1, cg1] = SAWG(N, T, lbS, ubS, dim, fobj);
        rng(seed, 'twister');
        [fb2, pb2, cg2] = SAWG(N, T, lbS, ubS, dim, fobj);

        check(isscalar(fb1) && isfinite(fb1) && ...
              isequal(size(pb1), [1, dim]) && all(isfinite(pb1)) && ...
              all(pb1 >= lbS) && all(pb1 <= ubS), ...
            sprintf('SAWG scalar bounds: valid output (fbest=%.12g)', fb1));
        check(isequal(size(cg1), [1, T]) && all(isfinite(cg1)) && ...
              all(diff(cg1) <= 1e-12) && abs(cg1(end) - fb1) <= 1e-12, ...
            'SAWG scalar bounds: convergence curve shape, monotonicity, endpoint');
        check(abs(fobj(pb1) - fb1) <= 1e-12 * max(1, abs(fb1)), ...
            'SAWG scalar bounds: fobj(pbest) matches fbest');
        check(isequal(fb1, fb2) && isequal(pb1, pb2) && isequal(cg1, cg2), ...
            'SAWG scalar bounds: seeded bit-exact determinism');

        % 4. SAWG heterogeneous vector bounds
        rng(seed, 'twister');
        [fbV, pbV, cgV] = SAWG(N, T, lbV, ubV, dim, fobj);
        check(isscalar(fbV) && isfinite(fbV) && ...
              isequal(size(pbV), [1, dim]) && all(isfinite(pbV)) && ...
              all(pbV >= lbV) && all(pbV <= ubV) && ...
              isequal(size(cgV), [1, T]) && all(diff(cgV) <= 1e-12) && ...
              abs(fobj(pbV) - fbV) <= 1e-12 * max(1, abs(fbV)), ...
            sprintf('SAWG vector bounds: valid output and monotonicity (fbest=%.12g)', fbV));

        % 5. demo() standalone check
        demoRes = demo();
        check(isfinite(demoRes.fbest) && demoRes.fbest < 1 + 1e-6 && ...
              abs(demoRes.reEvaluatedFbest - demoRes.fbest) <= 1e-12, ...
            sprintf('demo() converged cleanly (fbest=%.12g, elapsed=%.3fs)', ...
            demoRes.fbest, demoRes.elapsedSec));

    catch ME
        passed = false;
        failures{end+1} = sprintf('Unhandled exception: %s', ME.message);
        logMsg('[FAIL] Unhandled exception: %s', ME.getReport('extended', 'hyperlinks', 'off'));
    end

    if passed
        logMsg('=== VERIFY_SAWG: ALL CHECKS PASSED ===');
    else
        logMsg('=== VERIFY_SAWG: FAILED (%d failure(s)) ===', numel(failures));
    end

    report = struct('passed', passed, 'failures', {failures}, 'logFile', logFile);
    if nargout == 0 && ~passed
        error('SAWG:VerificationFailed', 'verify_sawg failed (%d failure(s)). See %s', ...
            numel(failures), logFile);
    end
end
