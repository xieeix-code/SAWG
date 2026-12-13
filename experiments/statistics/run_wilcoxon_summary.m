function results = run_wilcoxon_summary(varargin)
% RUN_WILCOXON_SUMMARY  Reproduce Tables 1-2 Wilcoxon +/~/- summaries from CSVs.
%
%   results = RUN_WILCOXON_SUMMARY() aggregates the archived pairwise
%   Wilcoxon sign tables under results/summary/statistics/ across function
%   categories (Unimodal, Multimodal, Hybrid, Composite, Total) for:
%     - CEC2017 (10D, 30D, 50D, 100D; 29 functions, F2 excluded)
%     - CEC2020 (10D, 30D, 50D, 100D; 10 functions, F1-F10)
%
%   Every aggregated Total (+/~/-) is cross-checked against the archived
%   *_wilcoxon_counts.csv files.
%
%   Name-Value Options:
%     'ExportLatex' - Write LaTeX summary tables to OutDir (default: false)
%     'OutDir'      - Destination folder when ExportLatex is true
%                     (default: <repo>/outputs/statistics)
%     'Verbose'     - Print formatted summary tables (default: true)

    repoRoot = fileparts(fileparts(fileparts(mfilename('fullpath'))));
    defaultOutDir = fullfile(repoRoot, 'outputs', 'statistics');

    p = inputParser;
    addParameter(p, 'ExportLatex', false, @(v) islogical(v) && isscalar(v));
    addParameter(p, 'OutDir', defaultOutDir, @(v) ischar(v) || isstring(v));
    addParameter(p, 'Verbose', true, @(v) islogical(v) && isscalar(v));
    parse(p, varargin{:});

    exportLatex = p.Results.ExportLatex;
    outDir = char(p.Results.OutDir);
    verbose = p.Results.Verbose;

    statDir = fullfile(repoRoot, 'results', 'summary', 'statistics');
    dims = [10, 30, 50, 100];

    catDefs.cec2017 = { ...
        'Unimodal',   ["F1", "F3"]; ...
        'Multimodal', "F" + string(4:10); ...
        'Hybrid',     "F" + string(11:20); ...
        'Composite',  "F" + string(21:30)};

    catDefs.cec2020 = { ...
        'Unimodal',   "F1"; ...
        'Multimodal', "F" + string(2:4); ...
        'Hybrid',     "F" + string(5:7); ...
        'Composite',  "F" + string(8:10)};

    results = struct();
    allCountsMatch = true;

    suiteList = {'cec2017', 'cec2020'};
    for sIdx = 1:numel(suiteList)
        suiteKey = suiteList{sIdx};
        cats = catDefs.(suiteKey);
        suiteRes = struct();
        latexLines = strings(0, 1);

        for d = dims
            symPath = fullfile(statDir, sprintf('%s_%dd_wilcoxon_symbols.csv', suiteKey, d));
            cntPath = fullfile(statDir, sprintf('%s_%dd_wilcoxon_counts.csv', suiteKey, d));
            [dimRes, dimLatex] = aggregateDimension(symPath, cntPath, cats, d);
            suiteRes.(sprintf('D%d', d)) = dimRes;
            allCountsMatch = allCountsMatch && dimRes.countsMatchArchive;

            latexLines = [latexLines; dimLatex]; %#ok<AGROW>
            if d ~= dims(end)
                latexLines(end+1, 1) = "\midrule"; %#ok<AGROW>
            end
        end

        results.(suiteKey) = suiteRes;
        results.latexTables.(upper(suiteKey)) = latexLines;

        if verbose
            fprintf('=== Wilcoxon Summary: %s ===\n', upper(suiteKey));
            for d = dims
                dr = suiteRes.(sprintf('D%d', d));
                fprintf('-- %dD (archive total match: %d) --\n', d, dr.countsMatchArchive);
                disp(dr.summaryTable);
            end
        end
    end

    results.countsMatchArchive = allCountsMatch;

    if exportLatex
        if ~isfolder(outDir)
            mkdir(outDir);
        end
        writeUtf8Lines(fullfile(outDir, 'wilcoxon_cec2017_summary.tex'), results.latexTables.CEC2017);
        writeUtf8Lines(fullfile(outDir, 'wilcoxon_cec2020_summary.tex'), results.latexTables.CEC2020);
    end
end

function [dimRes, latexLines] = aggregateDimension(symPath, cntPath, cats, dimVal)
    if ~isfile(symPath)
        error('SAWG:MissingInputCSV', 'Wilcoxon symbols CSV not found: %s', symPath);
    end
    if ~isfile(cntPath)
        error('SAWG:MissingInputCSV', 'Wilcoxon counts CSV not found: %s', cntPath);
    end

    opts = detectImportOptions(symPath, 'Delimiter', ',', 'VariableNamingRule', 'preserve');
    opts = setvartype(opts, opts.VariableNames, 'string');
    tSym = readtable(symPath, opts);

    rowIds = strtrim(string(tSym{:, 1}));
    algNames = string(tSym.Properties.VariableNames(2:end));
    nAlgs = numel(algNames);
    nCats = size(cats, 1);

    symMat = strings(height(tSym), nAlgs);
    for j = 1:nAlgs
        col = string(tSym{:, j + 1});
        col(ismissing(col)) = "";
        symMat(:, j) = strtrim(col);
    end

    plusCounts = zeros(nCats + 1, nAlgs);
    tildeCounts = zeros(nCats + 1, nAlgs);
    minusCounts = zeros(nCats + 1, nAlgs);
    rowNames = strings(nCats + 1, 1);

    for c = 1:nCats
        rowNames(c) = string(cats{c, 1});
        funcMask = ismember(rowIds, cats{c, 2});
        if nnz(funcMask) ~= numel(cats{c, 2})
            error('SAWG:MissingFunctionRows', ...
                'Category %s expected %d functions but matched %d in %s.', ...
                cats{c, 1}, numel(cats{c, 2}), nnz(funcMask), symPath);
        end
        sub = symMat(funcMask, :);
        plusCounts(c, :)  = sum(sub == "+", 1);
        tildeCounts(c, :) = sum(sub == "~", 1);
        minusCounts(c, :) = sum(sub == "-", 1);
    end

    rowNames(end) = "Total";
    plusCounts(end, :)  = sum(plusCounts(1:nCats, :), 1);
    tildeCounts(end, :) = sum(tildeCounts(1:nCats, :), 1);
    minusCounts(end, :) = sum(minusCounts(1:nCats, :), 1);

    % Verify against archived counts CSV
    tCnt = readtable(cntPath, 'TextType', 'string', 'VariableNamingRule', 'preserve');
    cntAlgs = strtrim(string(tCnt.Algorithm));
    [okOrd, idxOrd] = ismember(algNames, cntAlgs);
    if ~all(okOrd)
        error('SAWG:AlgorithmMismatch', 'Counts CSV algorithms mismatch in %s', cntPath);
    end
    archPlus  = double(tCnt.Plus(idxOrd))';
    archTilde = double(tCnt.Tilde(idxOrd))';
    archMinus = double(tCnt.Minus(idxOrd))';

    countsMatch = isequal(plusCounts(end, :), archPlus) && ...
        isequal(tildeCounts(end, :), archTilde) && ...
        isequal(minusCounts(end, :), archMinus);

    % Build formatted table and LaTeX rows
    formatted = strings(nCats + 1, nAlgs);
    for r = 1:(nCats + 1)
        for j = 1:nAlgs
            formatted(r, j) = sprintf('%d/%d/%d', ...
                plusCounts(r, j), tildeCounts(r, j), minusCounts(r, j));
        end
    end

    summaryTbl = array2table(formatted, 'VariableNames', cellstr(algNames));
    summaryTbl = addvars(summaryTbl, rowNames, 'Before', 1, 'NewVariableNames', {'Category'});

    latexLines = strings(nCats + 3, 1);
    latexLines(1) = sprintf('\\multirow{5}{*}{%dDim}', dimVal);
    for c = 1:nCats
        latexLines(c + 1) = sprintf('& %-10s & %s \\\\', ...
            rowNames(c), strjoin(formatted(c, :), ' & '));
    end
    latexLines(nCats + 2) = '\cmidrule(lr){2-11}';
    latexLines(nCats + 3) = sprintf('& %-10s & %s \\\\', ...
        rowNames(end), strjoin(formatted(end, :), ' & '));

    dimRes = struct( ...
        'dim', dimVal, ...
        'algNames', algNames, ...
        'categories', rowNames, ...
        'plus', plusCounts, ...
        'tilde', tildeCounts, ...
        'minus', minusCounts, ...
        'formatted', formatted, ...
        'summaryTable', summaryTbl, ...
        'countsMatchArchive', countsMatch, ...
        'symbolsFile', symPath, ...
        'countsFile', cntPath);
end

function writeUtf8Lines(filePath, lines)
    fid = fopen(filePath, 'w', 'n', 'UTF-8');
    if fid == -1
        error('SAWG:WriteFailed', 'Cannot write LaTeX file: %s', filePath);
    end
    cleanupFid = onCleanup(@() fclose(fid)); %#ok<NASGU>
    for k = 1:numel(lines)
        fprintf(fid, '%s\n', lines(k));
    end
end
