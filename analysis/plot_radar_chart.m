function fig = plot_radar_chart(rankMat, algNames, axisLabels, varargin)
% PLOT_RADAR_CHART  Plot per-algorithm Friedman rank polar radar subplots.
%
%   fig = PLOT_RADAR_CHART(rankMat, algNames, axisLabels) creates a 2x5
%   (or 2xceil(nalg/2)) polar radar chart showing each algorithm's
%   per-problem Friedman rank profile, where smaller radius indicates
%   better rank.
%
%   Name-Value Options:
%     'LabelStep' - Tick label stride along the polar axis (default: 1;
%                   use 3 for 29-function CEC2017 plots)
%     'Visible'   - Figure visibility: 'on' or 'off' (default: 'on')
%     'SavePath'  - Optional output image path (PNG/PDF); skipped if empty

    p = inputParser;
    addParameter(p, 'LabelStep', 1, @(v) isnumeric(v) && isscalar(v) && v >= 1);
    addParameter(p, 'Visible', 'on', @(v) ischar(v) || isstring(v));
    addParameter(p, 'SavePath', '', @(v) ischar(v) || isstring(v));
    parse(p, varargin{:});

    labelStep = max(1, round(p.Results.LabelStep));
    visMode = char(p.Results.Visible);
    savePath = char(p.Results.SavePath);

    [nItems, nAlgs] = size(rankMat);
    algNames = string(algNames);
    axisLabels = cellstr(string(axisLabels));

    if numel(algNames) ~= nAlgs
        error('SAWG:DimensionMismatch', 'algNames length (%d) must match rankMat columns (%d).', ...
            numel(algNames), nAlgs);
    end
    if numel(axisLabels) ~= nItems
        error('SAWG:DimensionMismatch', 'axisLabels length (%d) must match rankMat rows (%d).', ...
            numel(axisLabels), nItems);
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

    thetaTicks = linspace(0, 2 * pi, nItems + 1);
    thetaTicks(end) = [];
    theta = [thetaTicks, thetaTicks(1)];

    nCols = ceil(nAlgs / 2);
    fig = figure('Color', 'w', 'Visible', visMode, ...
        'Units', 'pixels', 'Position', [80, 200, 1540, 620]);
    tl = tiledlayout(fig, 2, nCols, 'Padding', 'compact', 'TileSpacing', 'compact');

    for a = 1:nAlgs
        ax = polaraxes(tl);
        ax.Layout.Tile = a;
        r = [rankMat(:, a); rankMat(1, a)];
        c = colorMap(a, :);
        polarplot(ax, theta, r, 'Color', c, 'LineWidth', 1.4);
        hold(ax, 'on');
        polarplot(ax, theta, r, 'o', 'Color', c, 'MarkerFaceColor', c, 'MarkerSize', 3);

        ax.ThetaTick = rad2deg(thetaTicks(1:labelStep:end));
        ax.ThetaTickLabel = axisLabels(1:labelStep:end);
        ax.ThetaZeroLocation = 'top';
        ax.ThetaDir = 'clockwise';
        ax.RLim = [1, max(2, nAlgs)];
        ax.FontName = 'Times New Roman';
        ax.FontSize = 9;
        title(ax, char(algNames(a)), 'FontName', 'Times New Roman', ...
            'FontSize', 11, 'FontWeight', 'bold', 'Color', c);
    end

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
