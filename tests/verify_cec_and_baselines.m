function report = verify_cec_and_baselines(varargin)
% VERIFY_CEC_AND_BASELINES  Verify CEC2017/2020 wrappers, manifests,
%   optional local MEX/input_data regression, and baseline registry tools.
%
%   Zero-dependency public repo verification:
%     run(fullfile('tests', 'verify_cec_and_baselines.m'))
%
%   Optional local full-regression verification (pointing to local CEC folders):
%     verify_cec_and_baselines('Cec2017Dir', path17, 'Cec2020Dir', path20)
%
%   Name-Value Options:
%     'Cec2017Dir'   - Optional local CEC2017 directory containing mex + input_data/
%     'Cec2020Dir'   - Optional local CEC2020 directory containing mex + input_data/
%     'BaselinesDir' - Optional local external baselines directory
%
%   Log written to outputs/verify_cec_and_baselines_log.txt (ignored by Git).

    thisDir = fileparts(mfilename('fullpath'));
    rootDir = fileparts(thisDir);
    outDir = fullfile(rootDir, 'outputs');
    if ~isfolder(outDir), mkdir(outDir); end

    p = inputParser;
    addParameter(p, 'Cec2017Dir', '', @(v) ischar(v) || isstring(v));
    addParameter(p, 'Cec2020Dir', '', @(v) ischar(v) || isstring(v));
    addParameter(p, 'BaselinesDir', '', @(v) ischar(v) || isstring(v));
    parse(p, varargin{:});

    cec17Dir = char(p.Results.Cec2017Dir);
    cec20Dir = char(p.Results.Cec2020Dir);
    baseDir  = char(p.Results.BaselinesDir);

    logFile = fullfile(outDir, 'verify_cec_and_baselines_log.txt');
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

        logMsg('=== SAWG CEC2017/2020 & Baselines Verification ===');
        logMsg('Timestamp      : %s', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
        logMsg('MATLAB version : %s', version);

        % 1. CEC wrapper interface & invalid ID guard checks
        dims = [10, 30, 50, 100];
        wrapOk = true;
        for d = dims
            fn17 = str2func(sprintf('CEC17_D%d', d));
            [lb17, ub17, dm17, fh17] = fn17(1);
            [lb17s, ub17s, dm17s, fh17s] = fn17('F30');
            if lb17 ~= -100 || ub17 ~= 100 || dm17 ~= d || ~isa(fh17, 'function_handle') || ...
               lb17s ~= -100 || ub17s ~= 100 || dm17s ~= d || ~isa(fh17s, 'function_handle')
                wrapOk = false;
            end

            fn20 = str2func(sprintf('CEC20_D%d', d));
            [lb20, ub20, dm20, fh20] = fn20('F10');
            if lb20 ~= -100 || ub20 ~= 100 || dm20 ~= d || ~isa(fh20, 'function_handle')
                wrapOk = false;
            end
        end
        check(wrapOk, 'All 8 CEC17/CEC20 dimension wrappers return expected bounds, dim, and handle');

        % Negative guards for CEC17 F2 (excluded) and CEC20 F11 (out of range)
        threw17F2 = false;
        try, CEC17_D10(2); catch ME, threw17F2 = strcmp(ME.identifier, 'SAWG:InvalidFunctionId'); end
        threw20F11 = false;
        try, CEC20_D10(11); catch ME, threw20F11 = strcmp(ME.identifier, 'SAWG:InvalidFunctionId'); end
        check(threw17F2 && threw20F11, 'CEC negative guards reject deprecated CEC17 F2 and invalid CEC20 F11');

        % 2. Manifest and reference table integrity
        mTbl = readtable(fullfile(rootDir, 'benchmarks', 'cec_input_manifest.csv'), ...
            'Delimiter', ',', 'TextType', 'string', 'VariableNamingRule', 'preserve');
        rTbl = readtable(fullfile(rootDir, 'benchmarks', 'cec_reference_values.csv'), ...
            'Delimiter', ',', 'TextType', 'string', 'VariableNamingRule', 'preserve');
        n17m = sum(mTbl.year == "CEC2017");
        n20m = sum(mTbl.year == "CEC2020");
        n17r = sum(rTbl.year == "CEC2017");
        n20r = sum(rTbl.year == "CEC2020");
        check(n17m == 328 && n20m == 165, ...
            sprintf('cec_input_manifest.csv row counts verified (CEC2017=%d, CEC2020=%d)', n17m, n20m));
        check(n17r == 116 && n20r == 40, ...
            sprintf('cec_reference_values.csv row counts verified (CEC2017=%d, CEC2020=%d)', n17r, n20r));

        % 3. CEC2017 & CEC2020 validators (graceful without local files; full check if provided)
        if isempty(cec17Dir)
            r17 = validate_cec2017();
        else
            r17 = validate_cec2017('InputDir', cec17Dir);
        end
        if isempty(cec20Dir)
            r20 = validate_cec2020();
        else
            r20 = validate_cec2020('InputDir', cec20Dir);
        end

        check(r17.interfacesReady && r20.interfacesReady, ...
            'validate_cec2017 and validate_cec2020 report interfacesReady=true');

        if r17.mexPresent && r17.inputDataPresent
            check(r17.manifestExactMatch && r17.reloadVerified && strcmp(r17.regressionStatus, 'passed'), ...
                sprintf('CEC2017 full local check: manifest=%d (328 files), reload=%d, refs=%d/%d (maxRelErr=%.3e)', ...
                r17.manifestExactMatch, r17.reloadVerified, r17.refChecked - r17.refFailed, ...
                r17.refChecked, r17.maxRelErr));
        else
            check(strcmp(r17.regressionStatus, 'not_run_missing_local_mex_or_data'), ...
                'CEC2017 validator gracefully reports absent local MEX/input_data');
        end

        if r20.mexPresent && r20.inputDataPresent
            check(r20.manifestExactMatch && r20.reloadVerified && strcmp(r20.regressionStatus, 'passed'), ...
                sprintf('CEC2020 full local check: manifest=%d (165 files), reload=%d, refs=%d/%d (maxRelErr=%.3e)', ...
                r20.manifestExactMatch, r20.reloadVerified, r20.refChecked - r20.refFailed, ...
                r20.refChecked, r20.maxRelErr));
        else
            check(strcmp(r20.regressionStatus, 'not_run_missing_local_mex_or_data'), ...
                'CEC2020 validator gracefully reports absent local MEX/input_data');
        end

        % 4. Baseline registry & validator
        if isempty(baseDir)
            bVal = validate_baselines();
        else
            bVal = validate_baselines({}, baseDir);
        end
        check(height(bVal.summary) == 9, ...
            sprintf('validate_baselines tracks all 9 published baselines (present=%d, passedBoth=%d)', ...
            bVal.numPresent, bVal.numPassedBoth));
        if bVal.numPresent > 0
            check(bVal.allPresentValid, ...
                sprintf('All %d present external baselines passed scalar/vector/header contract', bVal.numPresent));
        else
            check(bVal.numPresent == 0 && bVal.allPresentValid, ...
                'validate_baselines runs cleanly with 0 external third-party baselines present');
        end

    catch ME
        passed = false;
        failures{end+1} = sprintf('Unhandled exception: %s', ME.message);
        logMsg('[FAIL] Unhandled exception: %s', ME.getReport('extended', 'hyperlinks', 'off'));
    end

    if passed
        logMsg('=== VERIFY_CEC_AND_BASELINES: ALL CHECKS PASSED ===');
    else
        logMsg('=== VERIFY_CEC_AND_BASELINES: FAILED (%d failure(s)) ===', numel(failures));
    end

    report = struct('passed', passed, 'failures', {failures}, 'logFile', logFile);
    if nargout == 0 && ~passed
        error('SAWG:VerificationFailed', 'verify_cec_and_baselines failed (%d failure(s)). See %s', ...
            numel(failures), logFile);
    end
end
