function [latexLines, winCounts] = export_latex_table(meanCsvPath, stdCsvPath, outTexPath, varargin)
% EXPORT_LATEX_TABLE  Export benchmark mean/std summary CSVs to LaTeX rows.
%
%   [latexLines, winCounts] = EXPORT_LATEX_TABLE(meanCsvPath, stdCsvPath, outTexPath)
%   reads mean and standard deviation summary CSVs, aligns functions by
%   Func ID, bolds the lowest-mean algorithm(s) per function, appends a
%   Rank First summary row, and optionally writes UTF-8 LaTeX rows to
%   outTexPath.
%
%   Name-Value Options:
%     'Format' - printf numeric format string (default: '%.2E')

    p = inputParser;
    addParameter(p, 'Format', '%.2E', @(v) ischar(v) || isstring(v));
    parse(p, varargin{:});
    numFmt = char(p.Results.Format);

    if ~isfile(meanCsvPath)
        error('SAWG:MissingInputCSV', 'Mean CSV not found: %s', meanCsvPath);
    end
    if ~isfile(stdCsvPath)
        error('SAWG:MissingInputCSV', 'Std CSV not found: %s', stdCsvPath);
    end

    tMean = readtable(meanCsvPath, 'TextType', 'string', 'VariableNamingRule', 'preserve');
    tStd = readtable(stdCsvPath, 'TextType', 'string', 'VariableNamingRule', 'preserve');

    funcMean = strtrim(string(tMean{:, 1}));
    funcStd = strtrim(string(tStd{:, 1}));
    [ok, idx] = ismember(funcMean, funcStd);
    if ~all(ok) || numel(unique(funcMean)) ~= numel(funcMean)
        error('SAWG:FunctionMismatch', 'Func IDs differ between mean and std CSVs.');
    end
    tStd = tStd(idx, :);

    algCols = tMean.Properties.VariableNames(2:end);
    if ~isequal(algCols, tStd.Properties.VariableNames(2:end))
        error('SAWG:ColumnMismatch', 'Algorithm columns differ between mean and std CSVs.');
    end

    nFuncs = height(tMean);
    nAlgs = numel(algCols);
    meanMat = zeros(nFuncs, nAlgs);
    stdMat = zeros(nFuncs, nAlgs);
    for j = 1:nAlgs
        meanMat(:, j) = double(tMean{:, j + 1});
        stdMat(:, j) = double(tStd{:, j + 1});
    end

    winCounts = zeros(1, nAlgs);
    latexLines = strings(2 * nFuncs + 1, 1);
    lineIdx = 0;

    for i = 1:nFuncs
        rowMin = min(meanMat(i, :));
        isBest = abs(meanMat(i, :) - rowMin) <= 1e-12 * max(1, abs(rowMin));
        winCounts = winCounts + double(isBest);

        meanCells = strings(1, nAlgs);
        stdCells = strings(1, nAlgs);
        for j = 1:nAlgs
            mStr = sprintf(numFmt, meanMat(i, j));
            sStr = sprintf(numFmt, stdMat(i, j));
            if isBest(j)
                meanCells(j) = sprintf('\\textbf{%s}', mStr);
            else
                meanCells(j) = string(mStr);
            end
            stdCells(j) = string(sStr);
        end

        lineIdx = lineIdx + 1;
        latexLines(lineIdx) = sprintf('$%s$ & Mean & %s \\\\', ...
            formatFuncId(funcMean(i)), strjoin(meanCells, ' & '));
        lineIdx = lineIdx + 1;
        latexLines(lineIdx) = sprintf(' & Std & %s \\\\', strjoin(stdCells, ' & '));
    end

    countCells = compose('%d', winCounts);
    latexLines(end) = sprintf(' & Rank First & %s \\\\', strjoin(countCells, ' & '));

    if nargin >= 3 && ~isempty(outTexPath)
        outFolder = fileparts(char(outTexPath));
        if ~isempty(outFolder) && ~isfolder(outFolder)
            mkdir(outFolder);
        end
        fid = fopen(char(outTexPath), 'w', 'n', 'UTF-8');
        if fid == -1
            error('SAWG:WriteFailed', 'Cannot write LaTeX file: %s', char(outTexPath));
        end
        cleanupFid = onCleanup(@() fclose(fid)); %#ok<NASGU>
        for k = 1:numel(latexLines)
            fprintf(fid, '%s\n', latexLines(k));
        end
    end
end

function texId = formatFuncId(rawId)
    tok = regexp(char(rawId), '^F(\d+)$', 'tokens', 'once');
    if ~isempty(tok)
        texId = sprintf('F_{%s}', tok{1});
    else
        texId = char(rawId);
    end
end
