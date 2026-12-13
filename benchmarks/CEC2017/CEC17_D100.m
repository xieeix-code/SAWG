function [lb, ub, dim, fobj] = CEC17_D100(F)
% CEC17_D100  CEC2017 100-dimensional benchmark function interface.
%   Returns [-100, 100] bounds, dim = 100, and objective handle fobj for
%   F in {1, 3..30} (accepts numeric ID or 'F1'..'F30'; F2 is deprecated).

    dim = 100;
    lb = -100;
    ub = 100;
    fIdx = parseCecFuncId(F, 1, 30, 2, 'CEC2017');
    fobj = @(x) evalCec17(x, dim, fIdx);
end

function y = evalCec17(x, expectedDim, fIdx)
    if isvector(x)
        if numel(x) ~= expectedDim
            error('SAWG:InvalidDimension', 'Expected %d-element vector, got %d.', expectedDim, numel(x));
        end
        y = cec17_func(reshape(double(x), expectedDim, 1), fIdx);
    else
        if size(x, 2) ~= expectedDim
            error('SAWG:InvalidDimension', 'Expected N-by-%d matrix, got %d columns.', expectedDim, size(x, 2));
        end
        y = cec17_func(double(x)', fIdx);
    end
end

function id = parseCecFuncId(F, minId, maxId, excludedIds, suiteName)
    if ischar(F) || isstring(F)
        s = upper(strtrim(char(F)));
        if startsWith(s, 'F'), s = s(2:end); end
        id = str2double(s);
    else
        id = double(F);
    end
    if ~isscalar(id) || ~isfinite(id) || id ~= floor(id) || id < minId || id > maxId || ismember(id, excludedIds)
        error('SAWG:InvalidFunctionId', 'Invalid %s function ID.', suiteName);
    end
end
