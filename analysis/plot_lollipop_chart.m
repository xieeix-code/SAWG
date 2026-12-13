function fig = plot_lollipop_chart(avgRanks, algNames, chi2, pVal, varargin)
% PLOT_LOLLIPOP_CHART  Plot sorted average Friedman rank lollipop chart.
%
%   fig = PLOT_LOLLIPOP_CHART(avgRanks, algNames, chi2, pVal) plots a
%   horizontal lollipop chart sorted by ascending average Friedman rank
%   (best algorithm at top) with the Friedman chi-square statistic and
%   p-value annotated in the title.
%
%   Name-Value Options:
%     'XLabel'   - Horizontal axis label (default: 'Average Friedman Rank')
%     'Visible'  - Figure visibility: 'on' or 'off' (default: 'on')
%     'SavePath' - Optional output image path (PNG/PDF); skipped if empty

    p = inputParser;
    addParameter(p, 'XLabel', 'Average Friedman Rank', @(v) ischar(v) || isstring(v));
    addParameter(p, 'Visible', 'on', @(v) ischar(v) || isstring(v));
    addParameter(p, 'SavePath', '', @(v) ischar(v) || isstring(v));
    parse(p, varargin{:});

    xLabelStr = char(p.Results.XLabel);
    visMode = char(p.Results.Visible);
    savePath = char(p.Results.SavePath);

    avgRanks = double(avgRanks(:))';
    algNames = string(algNames(:))';
    nAlgs = numel(avgRanks);
    if numel(algNames) ~= nAlgs
        error('SAWG:DimensionMismatch', 'algNames length must match avgRanks length.');
    end

    colorMap = [ ...
        0.0000, 0.4470, 0.7410; ...
        0.8500, 0.3250, 0.0980; ...
        0.9290, 0.6940, 0.1250; ...
        0.4940, 0.1840, 0.5560; ...
        0.4660, 0.6740, 0.1880; ...
        0.3010, 0.7450, 0.9330; ...
        0.6350, 0.0780, 0.1840; ...
        0.2500, 0.2500, 0.2500; ...
        0.7490, 0.7490, 0.0000; ...
        0.1720, 0.4940, 0.0000];
    if nAlgs > size(colorMap, 1)
        colorMap = lines(nAlgs);
    end

    [sortedRanks, idx] = sort(avgRanks, 'ascend');
    sortedAlgs = algNames(idx);

    fig = figure('Color', 'w', 'Visible', visMode, ...
        'Units', 'pixels', 'Position', [280, 260, 880, 500]);
    ax = axes(fig);
    hold(ax, 'on');

    maxRank = max(sortedRanks);
    textOffset = max(0.15, 0.03 * maxRank);

    for i = 1:nAlgs
        c = colorMap(idx(i), :);
        plot(ax, [0, sortedRanks(i)], [i, i], 'Color', c, 'LineWidth', 3.5);
        scatter(ax, sortedRanks(i), i, 130, c, 'filled');
        text(ax, sortedRanks(i) + textOffset, i, sprintf('%.2f', sortedRanks(i)), ...
            'Color', c, 'FontWeight', 'bold', 'FontName', 'Times New Roman', ...
            'FontSize', 12, 'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle');
    end

    yticks(ax, 1:nAlgs);
    yticklabels(ax, cellstr(sortedAlgs));
    set(ax, 'YDir', 'reverse', 'FontName', 'Times New Roman', 'FontSize', 12);
    ylim(ax, [0.5, nAlgs + 0.5]);
    xlim(ax, [0, maxRank * 1.18]);
    xlabel(ax, xLabelStr, 'FontName', 'Times New Roman', 'FontSize', 14);

    if pVal > 0 && pVal < 1e-3
        expn = floor(log10(pVal));
        coef = pVal / 10^expn;
        titleStr = sprintf('Friedman \\chi^2 = %.4f, p = %.4f \\times 10^{%d}', chi2, coef, expn);
    else
        titleStr = sprintf('Friedman \\chi^2 = %.4f, p = %.4e', chi2, pVal);
    end
    title(ax, titleStr, 'FontSize', 14, 'FontName', 'Times New Roman', 'Interpreter', 'tex');
    grid(ax, 'on');
    box(ax, 'on');

    if ~isempty(savePath)
        outFolder = fileparts(savePath);
        if ~isempty(outFolder) && ~isfolder(outFolder)
            mkdir(outFolder);
        end
        try
            exportgraphics(fig, savePath, 'Resolution', 300);
        catch
            saveas(fig, savePath);
        end
    end
end
