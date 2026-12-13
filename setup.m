function rootDir = setup()
% SETUP  Add SAWG repository source directories to the MATLAB search path.
%
%   setup() locates the repository root relative to this file and adds all
%   repository source directories to the MATLAB path while keeping
%   algorithms/ at the highest precedence (so repository SAWG.m and
%   initialization.m cannot be shadowed).
%
%   Note: Local third-party baselines under algorithms/baselines/external/
%   are NOT added automatically; call register_baselines() explicitly after
%   placing local baseline files. To compile local CEC MEX files, invoke
%   the year-specific script by path, e.g.:
%     run(fullfile('benchmarks', 'CEC2017', 'build_mex.m'))
%
%   rootDir = setup() also returns the resolved repository root path.

    rootDir = fileparts(mfilename('fullpath'));
    algDir = fullfile(rootDir, 'algorithms');

    if ~isfolder(algDir)
        error('SAWG:MissingAlgorithmsDir', ...
            'Expected directory not found: %s', algDir);
    end

    relDirs = { ...
        fullfile('algorithms', 'baselines'), ...
        'benchmarks', ...
        fullfile('benchmarks', 'CEC2017'), ...
        fullfile('benchmarks', 'CEC2020'), ...
        fullfile('benchmarks', 'engineering'), ...
        fullfile('experiments', 'statistics'), ...
        'analysis'};

    added = {};
    for k = 1:numel(relDirs)
        d = fullfile(rootDir, relDirs{k});
        if isfolder(d)
            addpath(d, '-begin');
            added{end+1} = d; %#ok<AGROW>
        end
    end

    % Prepend core algorithms/ last so it holds #1 path precedence
    addpath(algDir, '-begin');
    added = [{algDir}, added];

    if nargout == 0
        fprintf('SAWG paths configured (%d folders; root: %s)\n', numel(added), rootDir);
        clear rootDir;
    end
end
