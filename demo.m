function result = demo()
% DEMO  Run a minimal standalone SAWG example on a 10D shifted sphere.
%
%   demo() configures the repository path from its own location, fixes the
%   random seed for reproducibility, runs SAWG, and prints a summary.
%
%   result = demo() returns a struct containing fbest, pbest, cg, and
%   run metadata.

    rootDir = fileparts(mfilename('fullpath'));
    addpath(rootDir, '-begin');
    setup();

    seed = 42;
    N = 30;
    dim = 10;
    T = 50;
    lb = -5;
    ub = 5;
    fobj = @(x) 1 + sum(x .^ 2);

    rng(seed, 'twister');
    tStart = tic;
    [fbest, pbest, cg] = SAWG(N, T, lb, ub, dim, fobj);
    elapsedSec = toc(tStart);

    fCheck = fobj(pbest);
    fprintf('=== SAWG Minimal Standalone Demo ===\n');
    fprintf('MATLAB version : %s\n', version);
    fprintf('Random seed    : %d (twister)\n', seed);
    fprintf('Settings       : N=%d, dim=%d, T=%d, bounds=[%g, %g]\n', N, dim, T, lb, ub);
    fprintf('Best fitness   : %.12g (re-evaluated: %.12g)\n', fbest, fCheck);
    fprintf('Elapsed time   : %.4f s\n', elapsedSec);

    if nargout > 0
        result = struct( ...
            'seed', seed, ...
            'N', N, ...
            'dim', dim, ...
            'T', T, ...
            'lb', lb, ...
            'ub', ub, ...
            'fbest', fbest, ...
            'pbest', pbest, ...
            'cg', cg, ...
            'reEvaluatedFbest', fCheck, ...
            'elapsedSec', elapsedSec);
    end
end
