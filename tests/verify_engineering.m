function report = verify_engineering()
% VERIFY_ENGINEERING  Verify all 12 engineering problem definitions,
%   constraint evaluators, negative guards, and SAWG smoke runs on the 8
%   published paper engineering problems.
%
%   Run from repository root:
%     run(fullfile('tests', 'verify_engineering.m'))
%
%   Log written to outputs/verify_engineering_log.txt (ignored by Git).

    thisDir = fileparts(mfilename('fullpath'));
    rootDir = fileparts(thisDir);
    outDir = fullfile(rootDir, 'outputs');
    if ~isfolder(outDir), mkdir(outDir); end

    logFile = fullfile(outDir, 'verify_engineering_log.txt');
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

        logMsg('=== SAWG Engineering Benchmark Verification ===');
        logMsg('Timestamp      : %s', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
        logMsg('MATLAB version : %s', version);

        paperIds = [1, 2, 4, 6, 7, 8, 11, 12];
        expDims = [3, 4, 2, 4, 7, 4, 10, 5, 5, 5, 9, 7];

        % 1. Check all 12 definitions and constraint evaluator parity
        allDefOk = true;
        for id = 1:12
            [lb, ub, dim, fobj, info] = engineering_problems(id);
            xMid = 0.5 * (lb + ub);
            fVal = fobj(xMid);
            [~, viol, ~, det] = evaluate_engineering_constraints(id, xMid);
            okOne = (dim == expDims(id)) && ...
                    isequal(size(lb), [1, dim]) && isequal(size(ub), [1, dim]) && ...
                    all(lb < ub) && ...
                    (info.isPaperProblem == ismember(id, paperIds)) && ...
                    isfinite(fVal) && isfinite(det.fitness) && isfinite(viol) && ...
                    abs(fVal - det.fitness) <= 1e-12 * max(1, abs(fVal));
            if ~okOne
                allDefOk = false;
                logMsg('[FAIL] Problem %d (%s) definition/parity check failed', id, info.key);
            end
        end
        check(allDefOk, 'All 12 engineering_problems definitions & evaluate_engineering_constraints parity');

        % 2. String-key lookup check
        [~, ~, dKey, ~, infoKey] = engineering_problems('tension_compression_spring');
        check(dKey == 3 && infoKey.id == 1 && infoKey.isPaperProblem, ...
            'String key lookup (tension_compression_spring -> ID 1, dim=3)');

        % 3. Negative guard: wrong decision vector length
        threwBadLen = false;
        try
            evaluate_engineering_constraints(1, [0.1, 0.5]);
        catch ME
            threwBadLen = strcmp(ME.identifier, 'SAWG:InvalidVectorLength');
        end
        check(threwBadLen, 'Negative guard: wrong vector length throws SAWG:InvalidVectorLength');

        % 4. Short SAWG smoke optimization on all 8 published paper problems
        for id = paperIds
            [lb, ub, dim, fobj, info] = engineering_problems(id);
            rng(42, 'twister');
            [fb, pb, cg] = SAWG(20, 40, lb, ub, dim, fobj);
            [isFeas, viol, ~, det] = evaluate_engineering_constraints(id, pb);
            okRun = isfinite(fb) && isequal(size(pb), [1, dim]) && ...
                    all(pb >= lb) && all(pb <= ub) && ...
                    isequal(size(cg), [1, 40]) && all(diff(cg) <= 1e-12) && ...
                    abs(fobj(pb) - fb) <= 1e-9 * max(1, abs(fb)) && ...
                    abs(det.fitness - fb) <= 1e-9 * max(1, abs(fb));
            check(okRun, sprintf('Paper Problem %2d (%-23s): smoke SAWG fbest=%.6g, feasible=%d, viol=%.3g', ...
                id, info.key, fb, isFeas, viol));
        end

    catch ME
        passed = false;
        failures{end+1} = sprintf('Unhandled exception: %s', ME.message);
        logMsg('[FAIL] Unhandled exception: %s', ME.getReport('extended', 'hyperlinks', 'off'));
    end

    if passed
        logMsg('=== VERIFY_ENGINEERING: ALL CHECKS PASSED ===');
    else
        logMsg('=== VERIFY_ENGINEERING: FAILED (%d failure(s)) ===', numel(failures));
    end

    report = struct('passed', passed, 'failures', {failures}, 'logFile', logFile);
    if nargout == 0 && ~passed
        error('SAWG:VerificationFailed', 'verify_engineering failed (%d failure(s)). See %s', ...
            numel(failures), logFile);
    end
end
