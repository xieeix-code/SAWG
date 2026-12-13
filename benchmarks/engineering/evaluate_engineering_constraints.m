function [isFeasible, violation, g, details] = evaluate_engineering_constraints(problemId, x)
% EVALUATE_ENGINEERING_CONSTRAINTS  Evaluate feasibility and constraint
%   violations for any of the 12 engineering benchmarks.
%
%   [isFeasible, violation, g, details] = EVALUATE_ENGINEERING_CONSTRAINTS(problemId, x)
%
%   Outputs:
%     isFeasible - Logical scalar: true iff all inequality residuals satisfy
%                  g <= 0, all equality residuals satisfy h == 0, and values
%                  are finite.
%     violation  - L1 total constraint violation: sum(max(0, g)) + sum(abs(h)).
%     g          - Inequality constraint residual row vector (empty if none).
%     details    - Struct with rawObjective, equalityResiduals, penalty,
%                  fitness, maxViolation, boundsFeasible, isPaperProblem.

    [lb, ub, dim, ~, info] = engineering_problems(problemId);
    if ~isnumeric(x) || numel(x) ~= dim
        error('SAWG:InvalidVectorLength', ...
            'Problem %d (%s) requires %d variables, got %d.', ...
            info.id, info.key, dim, numel(x));
    end

    xRow = double(reshape(x, 1, dim));
    [f, g, h, penalty, fitness] = info.evalDetail(xRow);

    posG = max(0, g);
    absH = abs(h);
    allViol = [posG(:); absH(:)];
    if isempty(allViol)
        violation = 0;
        maxViol = 0;
        isFeasible = isfinite(f);
    else
        violation = sum(allViol);
        maxViol = max(allViol);
        isFeasible = all(isfinite(g)) && all(g <= 0) && all(isfinite(h)) && all(h == 0) && isfinite(f);
    end

    boundsFeasible = all(isfinite(xRow)) && all(xRow >= lb) && all(xRow <= ub);

    details = struct( ...
        'problemId', info.id, ...
        'problemKey', info.key, ...
        'isPaperProblem', info.isPaperProblem, ...
        'rawObjective', f, ...
        'equalityResiduals', h, ...
        'penalty', penalty, ...
        'fitness', fitness, ...
        'maxViolation', maxViol, ...
        'boundsFeasible', boundsFeasible, ...
        'penaltyFactor', info.penaltyFactor);
end
