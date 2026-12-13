function results = run_friedman_analysis(varargin)
% RUN_FRIEDMAN_ANALYSIS  Reproduce Friedman ranking tests from published CSVs.
%
%   results = RUN_FRIEDMAN_ANALYSIS() computes per-function / per-problem
%   ascending tied ranks and Friedman test statistics (chi-square, df,
%   p-value, average ranks, rank standard deviations) purely from the
%   summary CSVs in results/summary/:
%     - CEC2017 mean CSVs (10D, 30D, 50D, 100D; 29 functions each)
%     - CEC2020 mean CSVs (10D, 30D, 50D, 100D; 10 functions each)
%     - 8 published engineering problem CSVs (Mean row and Std row)
%
%   Name-Value Options:
%     'ExportCsv' - Write summary tables to OutDir (default: false)
%     'OutDir'    - Destination folder when ExportCsv is true
%                   (default: <repo>/outputs/statistics)
%     'Verbose'   - Print formatted console summary (default: true)
%
%   Requires: Statistics and Machine Learning Toolbox (tiedrank, friedman).

    repoRoot = fileparts(fileparts(fileparts(mfilename('fullpath'))));
    defaultOutDir = fullfile(repoRoot, 'outputs', 'statistics');

    p = inputParser;
    addParameter(p, 'ExportCsv', false, @(v) islogical(v) && isscalar(v));
    addParameter(p, 'OutDir', defaultOutDir, @(v) ischar(v) || isstring(v));
    addParameter(p, 'Verbose', true, @(v) islogical(v) && isscalar(v));
    parse(p, varargin{:});

    exportCsv = p.Results.ExportCsv;
    outDir = char(p.Results.OutDir);
    verbose = p.Results.Verbose;

    cecDir = fullfile(repoRoot, 'results', 'summary', 'cec');
    engDir = fullfile(repoRoot, 'results', 'summary', 'engineering');

    dims = [10, 30, 50, 100];
    results = struct();
    summaryRows = {};

    % 1. CEC2017 & CEC2020 mean CSVs
    suiteDefs = { ...
        'CEC2017', 'cec2017'; ...
        'CEC2020', 'cec2020'};

    for sIdx = 1:size(suiteDefs, 1)
        suiteName = suiteDefs{sIdx, 1};
        filePrefix = suiteDefs{sIdx, 2};
        suiteStruct = struct();
        for d = dims
            csvPath = fullfile(cecDir, sprintf('%s_%dd_mean.csv', filePrefix, d));
            [valMat, algNames, rowLabels] = loadCecMetricCsv(csvPath);
            entry = computeFriedmanBlock(valMat, algNames, rowLabels, ...
                sprintf('%s %dD (Mean)', suiteName, d));
            entry.sourceFile = csvPath;
            suiteStruct.(sprintf('D%d', d)) = entry;
            summaryRows(end+1, :) = makeSummaryRow(suiteName, sprintf('%dD_Mean', d), entry); %#ok<AGROW>
        end
        results.(filePrefix) = suiteStruct;
    end

    % 2. Engineering 8 published problems (Mean and Std)
    engSpecs = { ...
        1,  'TC',  'eng_01_tension_spring.csv'; ...
        2,  'PV',  'eng_02_pressure_vessel.csv'; ...
        4,  'WB',  'eng_04_welded_beam.csv'; ...
        6,  'GT',  'eng_06_gear_train.csv'; ...
        7,  'REB', 'eng_07_rolling_element_bearing.csv'; ...
        8,  'CB',  'eng_08_cantilever_beam.csv'; ...
        11, 'PGT', 'eng_11_planetary_gear_train.csv'; ...
        12, 'RG',  'eng_12_robot_gripper.csv'};

    [engMeanMat, engStdMat, engAlgs, engLabels] = loadEngineeringMatrices(engDir, engSpecs);

    results.engineering_mean = computeFriedmanBlock(engMeanMat, engAlgs, engLabels, ...
        'Engineering 8 Problems (Mean)');
    results.engineering_std = computeFriedmanBlock(engStdMat, engAlgs, engLabels, ...
        'Engineering 8 Problems (Std)');

    summaryRows(end+1, :) = makeSummaryRow('Engineering', 'Mean', results.engineering_mean); %#ok<AGROW>
    summaryRows(end+1, :) = makeSummaryRow('Engineering', 'Std', results.engineering_std); %#ok<AGROW>

    results.summaryTable = cell2table(summaryRows, 'VariableNames', ...
        {'Suite', 'Setting', 'NumCases', 'SAWG_AvgRank', 'SAWG_RankPos', ...
         'BestAlgorithm', 'BestAvgRank', 'ChiSquare', 'DF', 'PValue'});

    if verbose
        fprintf('=== SAWG Pure-CSV Friedman Analysis ===\n');
        disp(results.summaryTable);
    end

    if exportCsv
        if ~isfolder(outDir)
            mkdir(outDir);
        end
        writetable(results.summaryTable, fullfile(outDir, 'friedman_summary.csv'));
        exportRankTable(results.cec2017.D10, fullfile(outDir, 'friedman_ranks_cec2017_10d.csv'));
        exportRankTable(results.cec2017.D30, fullfile(outDir, 'friedman_ranks_cec2017_30d.csv'));
        exportRankTable(results.cec2017.D50, fullfile(outDir, 'friedman_ranks_cec2017_50d.csv'));
        exportRankTable(results.cec2017.D100, fullfile(outDir, 'friedman_ranks_cec2017_100d.csv'));
        exportRankTable(results.cec2020.D10, fullfile(outDir, 'friedman_ranks_cec2020_10d.csv'));
        exportRankTable(results.cec2020.D30, fullfile(outDir, 'friedman_ranks_cec2020_30d.csv'));
        exportRankTable(results.cec2020.D50, fullfile(outDir, 'friedman_ranks_cec2020_50d.csv'));
        exportRankTable(results.cec2020.D100, fullfile(outDir, 'friedman_ranks_cec2020_100d.csv'));
        exportRankTable(results.engineering_mean, fullfile(outDir, 'friedman_ranks_engineering_mean.csv'));
        exportRankTable(results.engineering_std, fullfile(outDir, 'friedman_ranks_engineering_std.csv'));
    end
end

function [valMat, algNames, rowLabels] = loadCecMetricCsv(csvPath)
    if ~isfile(csvPath)
        error('SAWG:MissingInputCSV', 'CEC summary CSV not found: %s', csvPath);
    end
    tbl = readtable(csvPath, 'TextType', 'string', 'VariableNamingRule', 'preserve');
    rowLabels = string(tbl{:, 1});
    algNames = string(tbl.Properties.VariableNames(2:end));
    nRows = height(tbl);
    nAlgs = numel(algNames);
    valMat = zeros(nRows, nAlgs);
    for j = 1:nAlgs
        valMat(:, j) = double(tbl{:, j + 1});
    end
    if any(~isfinite(valMat(:)))
        error('SAWG:InvalidNumericCSV', 'Non-finite value detected in %s', csvPath);
    end
end

function [meanMat, stdMat, algNames, labels] = loadEngineeringMatrices(engDir, engSpecs)
    nProb = size(engSpecs, 1);
    labels = strings(nProb, 1);
    algNames = string.empty(1, 0);
    meanMat = [];
    stdMat = [];

    for i = 1:nProb
        labels(i) = string(engSpecs{i, 2});
        csvPath = fullfile(engDir, engSpecs{i, 3});
        if ~isfile(csvPath)
            error('SAWG:MissingInputCSV', 'Engineering CSV not found: %s', csvPath);
        end
        tbl = readtable(csvPath, 'TextType', 'string', 'VariableNamingRule', 'preserve');
        curAlgs = string(tbl.Properties.VariableNames(2:end));
        if i == 1
            algNames = curAlgs;
            meanMat = zeros(nProb, numel(algNames));
            stdMat = zeros(nProb, numel(algNames));
        elseif ~isequal(curAlgs, algNames)
            error('SAWG:ColumnMismatch', 'Algorithm columns mismatch in %s', csvPath);
        end

        rowKeys = strtrim(string(tbl{:, 1}));
        idxMean = find(strcmpi(rowKeys, 'Mean'), 1);
        idxStd = find(strcmpi(rowKeys, 'Std'), 1);
        if isempty(idxMean) || isempty(idxStd)
            error('SAWG:MissingMetricRow', 'Missing Mean or Std row in %s', csvPath);
        end
        for j = 1:numel(algNames)
            meanMat(i, j) = double(tbl{idxMean, j + 1});
            stdMat(i, j) = double(tbl{idxStd, j + 1});
        end
    end
end

function entry = computeFriedmanBlock(valMat, algNames, rowLabels, labelStr)
    [nCases, nAlgs] = size(valMat);
    rankMat = zeros(nCases, nAlgs);
    for r = 1:nCases
        rankMat(r, :) = tiedrank(valMat(r, :));
    end

    [pVal, tblF, stats] = friedman(rankMat, 1, 'off');
    chi2 = tblF{2, 5};
    df = tblF{2, 3};

    avgRanks = mean(rankMat, 1);
    stdRanks = std(rankMat, 0, 1);
    [sortedRanks, sortIdx] = sort(avgRanks, 'ascend');
    sortedAlgs = algNames(sortIdx);

    sawgIdx = find(algNames == "SAWG", 1);
    if isempty(sawgIdx)
        sawgRank = NaN;
        sawgPos = NaN;
    else
        sawgRank = avgRanks(sawgIdx);
        sawgPos = find(sortIdx == sawgIdx, 1);
    end

    entry = struct( ...
        'label', labelStr, ...
        'numCases', nCases, ...
        'algNames', algNames, ...
        'rowLabels', rowLabels, ...
        'values', valMat, ...
        'rankMat', rankMat, ...
        'avgRanks', avgRanks, ...
        'stdRanks', stdRanks, ...
        'sortedAlgorithms', sortedAlgs, ...
        'sortedRanks', sortedRanks, ...
        'sortIdx', sortIdx, ...
        'chi2', chi2, ...
        'df', df, ...
        'pValue', pVal, ...
        'friedmanTable', {tblF}, ...
        'friedmanStats', stats, ...
        'sawgAvgRank', sawgRank, ...
        'sawgRankPosition', sawgPos);
end

function row = makeSummaryRow(suiteName, settingStr, entry)
    row = { ...
        string(suiteName), ...
        string(settingStr), ...
        entry.numCases, ...
        entry.sawgAvgRank, ...
        entry.sawgRankPosition, ...
        entry.sortedAlgorithms(1), ...
        entry.sortedRanks(1), ...
        entry.chi2, ...
        entry.df, ...
        entry.pValue};
end

function exportRankTable(entry, outPath)
    t = table(entry.sortedAlgorithms(:), entry.sortedRanks(:), ...
        entry.stdRanks(entry.sortIdx(:))', (1:numel(entry.sortedAlgorithms))', ...
        'VariableNames', {'Algorithm', 'AverageFriedmanRank', 'StdFriedmanRank', 'Order'});
    writetable(t, outPath);
end
