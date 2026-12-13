function report = verify_statistics()
% VERIFY_STATISTICS  Verify published summary CSV manifests, pure-CSV
%   Friedman and Wilcoxon reproductions, LaTeX export, and figure helpers.
%
%   Run from repository root:
%     run(fullfile('tests', 'verify_statistics.m'))
%
%   Log written to outputs/verify_statistics_log.txt (ignored by Git).

    thisDir = fileparts(mfilename('fullpath'));
    rootDir = fileparts(thisDir);
    outDir = fullfile(rootDir, 'outputs');
    tmpOut = fullfile(outDir, 'verify_stat_tmp');
    if ~isfolder(outDir), mkdir(outDir); end
    if ~isfolder(tmpOut), mkdir(tmpOut); end

    logFile = fullfile(outDir, 'verify_statistics_log.txt');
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

        logMsg('=== SAWG Pure-CSV Statistics & Manifest Verification ===');
        logMsg('Timestamp      : %s', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
        logMsg('MATLAB version : %s', version);

        % 1. SHA-256 manifest verification across cec/ (32), engineering/ (8), statistics/ (32)
        manifestSpecs = { ...
            fullfile(rootDir, 'results', 'summary', 'cec'),         32, 'CEC summary CSVs'; ...
            fullfile(rootDir, 'results', 'summary', 'engineering'),  8, 'Engineering summary CSVs'; ...
            fullfile(rootDir, 'results', 'summary', 'statistics'),  32, 'Wilcoxon summary CSVs'};

        for m = 1:size(manifestSpecs, 1)
            dirPath = manifestSpecs{m, 1};
            expN = manifestSpecs{m, 2};
            desc = manifestSpecs{m, 3};
            mFile = fullfile(dirPath, 'manifest.csv');
            check(isfile(mFile), sprintf('%s: manifest.csv present', desc));
            if isfile(mFile)
                tbl = readtable(mFile, 'TextType', 'string', 'VariableNamingRule', 'preserve');
                hashOk = (height(tbl) == expN);
                badCount = 0;
                for r = 1:height(tbl)
                    fPath = fullfile(dirPath, char(tbl.published_file(r)));
                    if ~isfile(fPath) || ~strcmpi(fileSha256(fPath), char(tbl.sha256(r)))
                        hashOk = false;
                        badCount = badCount + 1;
                    end
                end
                check(hashOk, sprintf('%s: %d/%d SHA-256 hashes match manifest', ...
                    desc, height(tbl) - badCount, expN));
            end
        end

        % 2. Pure-CSV Friedman ranking analysis (10 settings)
        fr = run_friedman_analysis('Verbose', false, 'ExportCsv', true, 'OutDir', tmpOut);
        st = fr.summaryTable;
        check(height(st) == 10, 'run_friedman_analysis returns all 10 groups (CEC2017/2020 x 4D + Eng Mean/Std)');
        check(all(st.DF == 9) && all(st.ChiSquare > 0) && all(st.PValue < 0.05), ...
            'All 10 Friedman tests have df=9, chi2>0, and p<0.05');
        check(all(st.SAWG_RankPos == 1), ...
            'SAWG achieves #1 average Friedman rank across all 10 published settings');

        r17_10 = fr.cec2017.D10.sawgAvgRank;
        r17_30 = fr.cec2017.D30.sawgAvgRank;
        r17_50 = fr.cec2017.D50.sawgAvgRank;
        r17_100 = fr.cec2017.D100.sawgAvgRank;
        r20_10 = fr.cec2020.D10.sawgAvgRank;
        r20_30 = fr.cec2020.D30.sawgAvgRank;
        r20_50 = fr.cec2020.D50.sawgAvgRank;
        r20_100 = fr.cec2020.D100.sawgAvgRank;
        rEngM = fr.engineering_mean.sawgAvgRank;
        rEngS = fr.engineering_std.sawgAvgRank;

        logMsg('[INFO] CEC2017 SAWG avg ranks : 10D=%.2f, 30D=%.2f, 50D=%.2f, 100D=%.2f', ...
            r17_10, r17_30, r17_50, r17_100);
        logMsg('[INFO] CEC2020 SAWG avg ranks : 10D=%.2f, 30D=%.2f, 50D=%.2f, 100D=%.2f', ...
            r20_10, r20_30, r20_50, r20_100);
        logMsg('[INFO] Engineering SAWG ranks : Mean=%.2f (chi2=%.4f, p=%.3e), Std=%.2f (chi2=%.4f, p=%.3e)', ...
            rEngM, fr.engineering_mean.chi2, fr.engineering_mean.pValue, ...
            rEngS, fr.engineering_std.chi2, fr.engineering_std.pValue);

        check(strcmp(sprintf('%.2f', r17_10), '1.52') && strcmp(sprintf('%.2f', r17_100), '1.14'), ...
            'CEC2017 SAWG Friedman ranks match paper text (10D=1.52 -> 100D=1.14)');
        check(isfile(fullfile(tmpOut, 'friedman_summary.csv')), ...
            'run_friedman_analysis exported friedman_summary.csv');

        % 3. Pure-CSV Wilcoxon summary reproduction (Tables 1-2)
        wx = run_wilcoxon_summary('Verbose', false, 'ExportLatex', true, 'OutDir', tmpOut);
        check(wx.countsMatchArchive, ...
            'run_wilcoxon_summary: all 8 dimension totals match archived *_wilcoxon_counts.csv');

        t17_10 = wx.cec2017.D10.summaryTable;
        t17_100 = wx.cec2017.D100.summaryTable;
        t20_10 = wx.cec2020.D10.summaryTable;
        t20_100 = wx.cec2020.D100.summaryTable;
        check(t17_10.GWO(end) == "28/1/0" && t17_100.GWO(end) == "29/0/0" && ...
              t20_10.GWO(end) == "8/1/1" && t20_100.PSO(end) == "10/0/0", ...
            'Wilcoxon summary spot-checks match published Tables 1-2');
        check(isfile(fullfile(tmpOut, 'wilcoxon_cec2017_summary.tex')) && ...
              isfile(fullfile(tmpOut, 'wilcoxon_cec2020_summary.tex')), ...
            'run_wilcoxon_summary exported LaTeX summary tables');

        % 4. LaTeX table exporter & negative guard
        meanCsv = fullfile(rootDir, 'results', 'summary', 'cec', 'cec2017_10d_mean.csv');
        stdCsv  = fullfile(rootDir, 'results', 'summary', 'cec', 'cec2017_10d_std.csv');
        texOut  = fullfile(tmpOut, 'cec2017_10d_table.tex');
        [texLines, winCounts] = export_latex_table(meanCsv, stdCsv, texOut);
        check(numel(texLines) == 2 * 29 + 1 && isfile(texOut) && winCounts(end) > 0, ...
            sprintf('export_latex_table produced %d rows (SAWG first-place count=%d)', ...
            numel(texLines), winCounts(end)));

        % 5. Headless radar & lollipop plotting smoke tests
        radarPng = fullfile(tmpOut, 'test_radar.png');
        lolliPng = fullfile(tmpOut, 'test_lollipop.png');
        fR = plot_radar_chart(fr.cec2017.D100.rankMat, fr.cec2017.D100.algNames, ...
            fr.cec2017.D100.rowLabels, 'LabelStep', 3, 'Visible', 'off', 'SavePath', radarPng);
        close(fR);
        fL = plot_lollipop_chart(fr.cec2017.D100.avgRanks, fr.cec2017.D100.algNames, ...
            fr.cec2017.D100.chi2, fr.cec2017.D100.pValue, 'XLabel', 'Average Friedman Rank (100D)', ...
            'Visible', 'off', 'SavePath', lolliPng);
        close(fL);
        check(isfile(radarPng) && isfile(lolliPng), ...
            'plot_radar_chart and plot_lollipop_chart rendered and exported PNGs');

        % Clean temporary test outputs inside outputs/
        if isfolder(tmpOut)
            rmdir(tmpOut, 's');
        end

    catch ME
        passed = false;
        failures{end+1} = sprintf('Unhandled exception: %s', ME.message);
        logMsg('[FAIL] Unhandled exception: %s', ME.getReport('extended', 'hyperlinks', 'off'));
    end

    if passed
        logMsg('=== VERIFY_STATISTICS: ALL CHECKS PASSED ===');
    else
        logMsg('=== VERIFY_STATISTICS: FAILED (%d failure(s)) ===', numel(failures));
    end

    report = struct('passed', passed, 'failures', {failures}, 'logFile', logFile);
    if nargout == 0 && ~passed
        error('SAWG:VerificationFailed', 'verify_statistics failed (%d failure(s)). See %s', ...
            numel(failures), logFile);
    end
end

function hexStr = fileSha256(filePath)
    md = java.security.MessageDigest.getInstance('SHA-256');
    fid = fopen(filePath, 'rb');
    if fid == -1
        error('SAWG:ReadFailed', 'Cannot read file: %s', filePath);
    end
    cleanupFid = onCleanup(@() fclose(fid)); %#ok<NASGU>
    bytes = fread(fid, Inf, '*uint8');
    md.update(bytes);
    digest = typecast(md.digest(), 'uint8');
    hexStr = lower(sprintf('%02x', digest));
end
