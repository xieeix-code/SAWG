function [fbest, pbest, cg] = SAWG(N, T, lb, ub, dim, fobj)
% SAWG  Self-Adaptive AdamW-Guided Optimization.
%
%   [fbest, pbest, cg] = SAWG(N, T, lb, ub, dim, fobj) minimizes the
%   black-box objective function handle fobj over the box [lb, ub].
%
%   Reference:
%     Y. Xie, W. Li, C. Zhong, S. Gao, K. Xu, J. Tu, and B. Qin,
%     "Self-Adaptive AdamW-Guided Optimization: A Learning-Driven
%     Metaheuristic for Solving Complex Real-World Engineering Problems,"
%     Entropy, vol. 28, no. 6, art. 660, 2026.
%     DOI: 10.3390/e28060660
%
%   Inputs:
%     N    - Population size (integer >= 3).
%     T    - Maximum number of iterations (positive integer).
%     lb   - Lower bound (scalar or 1-by-dim row vector).
%     ub   - Upper bound (scalar or 1-by-dim row vector).
%     dim  - Problem dimensionality (positive integer).
%     fobj - Objective handle accepting a 1-by-dim row vector and returning
%            a scalar fitness value to minimize.
%
%   Outputs:
%     fbest - Best objective value found.
%     pbest - Best decision vector found (1-by-dim row vector).
%     cg    - Best-so-far convergence curve across iterations (1-by-T).
%
%   Dependencies:
%     - initialization.m (included in algorithms/)
%     - Statistics and Machine Learning Toolbox (for random('Normal', ...)
%       inside the local Mantegna Levy flight helper).

    if ~isscalar(N) || ~isnumeric(N) || N < 3 || N ~= floor(N)
        error('SAWG:InvalidPopulationSize', 'N must be an integer >= 3.');
    end
    if ~isscalar(T) || ~isnumeric(T) || T < 1 || T ~= floor(T)
        error('SAWG:InvalidIterations', 'T must be a positive integer.');
    end
    if ~isscalar(dim) || ~isnumeric(dim) || dim < 1 || dim ~= floor(dim)
        error('SAWG:InvalidDimension', 'dim must be a positive integer.');
    end

    VarSize = [1 dim];
    beta1 = 0.9;           % First-moment exponential decay rate
    beta2 = 0.999;         % Second-moment exponential decay rate
    epsilon = 1e-8;        % Numerical stability constant
    m = zeros(N, dim);     % First-moment estimate matrix
    v = zeros(N, dim);     % Second-moment estimate matrix
    wd0 = 0.01;            % Initial decoupled weight-decay coefficient
    lr_max = 1e-2;         % Maximum AdamW learning rate
    lr_min = 1e-4;         % Minimum cosine-annealed learning rate
    alpha = cos((1 - rand(N, 1)) * 2 * pi);

    fit = zeros(N, 1);
    bestpos = zeros(1, dim);
    fbest = inf;
    po = initialization(N, dim, ub, lb);

    % Evaluate initial population and record initial global best
    for i = 1:N
        fit(i) = fobj(po(i, :));
        if fit(i) <= fbest
            bestpos = po(i, :);
            fbest = fit(i);
        end
    end
    cg = zeros(1, T);
    pbest = bestpos;

    % Stagnation detection and adaptive restart parameters
    stall_count = 0;
    fbest_prev = fbest;
    stall_limit = 0.01 * T;
    restart_frac = 0.2;

    % Main optimization loop
    for t = 1:T
        sum_po = sum(po, 1); % Incrementally maintained population sum (1-by-dim)

        % Dynamic cosine-annealing schedule for learning rate and weight decay
        if t < 0.4 * T
            lr = lr_max;
        else
            lr = lr_min + 0.5 * (lr_max - lr_min) * (1 + cos(pi * t / T));
        end
        wd = wd0 * 0.5 * (1 + cos(pi * t / T));
        w = rand() * ((1 / T^2) * t^2 - 2 / T * t + 1 / 2);
        a = (1 - t / T) * rand(VarSize);
        xi = rand() * ((1 / T^2) * t^2 - 2 / T * t + 1);

        % Recursive intermediate line-state update and AdamW-guided interaction
        for i = 1:N
            for k = 1:dim/2
                if k == 1
                    npo_line = w .* po(i, :) + alpha(i) .* po(i, :);
                else
                    npo_line = po(i, :) + sin(2 * pi * t * dim) .* npo_line;
                end

                % O(1) sampling of two distinct peer indices a1, a2 ~= i
                r1 = randi(N - 1);
                a1 = r1 + (r1 >= i);
                r2 = randi(N - 2);
                x = r2 + (r2 >= min(i, a1));
                a2 = x + (x >= max(i, a1));
                zeta = ((fit(a1) - fit(i)) / abs(fit(a1) - fit(i) + epsilon));

                % Hybrid guidance vector combining population mean and elite direction
                po_mean = sum_po / N;
                P1 = (po_mean - npo_line);
                P2 = (bestpos - po(i, :));
                rank_ratio = (i - 1) / (N - 1);
                c2 = t / T * rank_ratio;
                c1 = 1 - c2;
                P = c1 * P1 + c2 * P2;

                % Pseudo-gradient AdamW update
                X_used = po(i, :);
                [f, m(i, :), v(i, :)] = adamw_gtdt( ...
                    X_used, P, lr, t, beta1, beta2, epsilon, m(i, :), v(i, :), wd);

                npo_1a = npo_line + zeta * a .* (f - po(a1, :)) - a .* (npo_line - po(a2, :));
                npo_1b = po(a1, :) + a .* (f - po(a2, :));

                % Vectorized dimension-wise candidate selection
                r1 = rand(1, dim);
                r2 = rand(1, dim);
                mask = (r1 ./ k) > r2;
                npo_line = npo_1a;
                npo_line(mask) = npo_1b(mask);

                npo_line = max(npo_line, lb);
                npo_line = min(npo_line, ub);

                newfit = fobj(npo_line);
                if newfit < fit(i)
                    old_i = po(i, :);
                    po(i, :) = npo_line;
                    fit(i) = newfit;
                    sum_po = sum_po + (po(i, :) - old_i);
                    if fit(i) <= fbest
                        bestpos = po(i, :);
                        fbest = fit(i);
                    end
                end
                a = rand(VarSize);
            end
        end

        % Sigmoid-scheduled Levy flight compensation
        p_min = 0.05;
        p_max = 0.60;
        s = 10;
        mu = 0.55;
        p0 = 1 / (1 + exp(-s * ((t / T) - mu)));
        p = p_min + (p_max - p_min) * p0;

        if rand <= p
            Step_length = levy(N, dim, 1.2);
            Elite = repmat(bestpos, N, 1);
            for i = 1:N
                candidate = Elite(i, :) + Step_length(i, :) * xi .* (Elite(i, :) - po(i, :) * (2 * t / T));
                candidate = max(candidate, lb);
                candidate = min(candidate, ub);
                candidate_fit = fobj(candidate);
                if candidate_fit < fit(i)
                    po(i, :) = candidate;
                    fit(i) = candidate_fit;
                end
            end
            po = max(po, lb);
            po = min(po, ub);
        end

        % Sort population and synchronized AdamW moment states by fitness
        newfit = fit.';
        [fbestN, sorted_indexes] = sort(newfit);
        po = po(sorted_indexes, :);
        fit = fit(sorted_indexes);
        m = m(sorted_indexes, :);
        v = v(sorted_indexes, :);

        if fbestN(1) < fbest
            bestpos = po(1, :);
            fbest = fbestN(1);
        end

        % Relative improvement check for stagnation counter (threshold = 0.01)
        improve_ratio_thr = 0.01;
        rel_improve = (fbest_prev - fbest) / (abs(fbest_prev) + eps);
        if rel_improve >= improve_ratio_thr
            stall_count = 0;
            fbest_prev = fbest;
        else
            stall_count = stall_count + 1;
        end

        % Opposition-based restart of worst individuals with moment reset
        if stall_count >= stall_limit
            n_restart = max(1, round(restart_frac * N));
            idx = (N - n_restart + 1) : N;

            po(idx, :) = lb + ub - po(idx, :) + 0.1 * randn(n_restart, dim) .* (ub - lb);
            po(idx, :) = max(po(idx, :), lb);
            po(idx, :) = min(po(idx, :), ub);

            for r = 1:n_restart
                ii = idx(r);
                fit(ii) = fobj(po(ii, :));
            end

            m(idx, :) = 0;
            v(idx, :) = 0;

            [fit, si2] = sort(fit);
            po = po(si2, :);
            m = m(si2, :);
            v = v(si2, :);

            if fit(1) < fbest
                fbest = fit(1);
                bestpos = po(1, :);
                fbest_prev = fbest;
            end

            stall_count = 0;
        end

        cg(t) = fbest;
        pbest = bestpos;
    end
end

function [f, m, v] = adamw_gtdt(X, P, lr, t, beta1, beta2, epsilon, m, v, wd)
% ADAMW_GTDT  Pseudo-gradient AdamW step with decoupled weight decay.
    P = P / (norm(P) + epsilon);
    C = 1 - rand;
    grad = X - C .* P;

    m = beta1 * m + (1 - beta1) * grad;
    v = beta2 * v + (1 - beta2) * (grad .^ 2);
    m_hat = m / (1 - beta1 ^ t);
    v_hat = v / (1 - beta2 ^ t);
    delta = lr * (m_hat ./ (sqrt(v_hat) + epsilon) + wd .* X);
    f = X - delta;
end

function [z] = levy(n, m, beta)
% LEVY  Generate Mantegna Levy flight steps (requires Statistics Toolbox).
    num = gamma(1 + beta) * sin(pi * beta / 2);
    den = gamma((1 + beta) / 2) * beta * 2^((beta - 1) / 2);
    sigma_u = (num / den)^(1 / beta);
    u = random('Normal', 0, sigma_u, n, m);
    v = random('Normal', 0, 1, n, m);
    z = u ./ (abs(v) .^ (1 / beta));
end
