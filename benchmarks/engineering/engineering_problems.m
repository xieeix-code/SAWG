function [lb, ub, dim, fobj, info] = engineering_problems(problemId)
% ENGINEERING_PROBLEMS  Unified 12-problem engineering optimization interface.
%
%   [lb, ub, dim, fobj, info] = ENGINEERING_PROBLEMS(problemId) returns the
%   variable bounds, dimensionality, penalized objective handle, and metadata
%   for constrained mechanical engineering problems (uniform penalty 1e3).
%
%   Published paper problems (Entropy 2026, 28(6), 660; [1,2,4,6,7,8,11,12]):
%      1 - Tension/compression spring design (dim=3)
%      2 - Pressure vessel design (dim=4)
%      4 - Welded beam design (dim=4)
%      6 - Gear train design (dim=4, unconstrained discrete)
%      7 - Rolling element bearing design (dim=10)
%      8 - Cantilever beam design (dim=5)
%     11 - Planetary gear train design (dim=9, discrete)
%     12 - Robot gripper design (dim=7)
%
%   Extended problems (not reported in the published paper):
%      3 - Three-bar truss design (dim=2)
%      5 - Speed reducer design (dim=7)
%      9 - Multiple disk clutch brake design (dim=5, discrete)
%     10 - Step-cone pulley design (dim=5)
%
%   All mathematical expressions preserve exact archived evaluation order.

    id = resolveProblemId(problemId);
    pf = 1e3;

    switch id
        case 1
            key = 'tension_compression_spring';
            titleStr = 'Tension/Compression Spring Design';
            isPaper = true;
            lb = [0.05, 0.25, 2];
            ub = [2, 1.3, 15];
            numIneq = 4; numEq = 0;
            evalDetail = @(x) evalSpring(x, pf);

        case 2
            key = 'pressure_vessel';
            titleStr = 'Pressure Vessel Design';
            isPaper = true;
            lb = [0, 0, 10, 10];
            ub = [99, 99, 200, 200];
            numIneq = 4; numEq = 0;
            evalDetail = @(x) evalPvd(x, pf);

        case 3
            key = 'three_bar_truss';
            titleStr = 'Three-Bar Truss Design';
            isPaper = false;
            lb = [0, 0];
            ub = [1, 1];
            numIneq = 3; numEq = 0;
            evalDetail = @(x) evalThreeBar(x, pf);

        case 4
            key = 'welded_beam';
            titleStr = 'Welded Beam Design';
            isPaper = true;
            lb = [0.1, 0.1, 0.1, 0.1];
            ub = [2, 10, 10, 2];
            numIneq = 7; numEq = 0;
            evalDetail = @(x) evalWeldedBeam(x, pf);

        case 5
            key = 'speed_reducer';
            titleStr = 'Speed Reducer Design';
            isPaper = false;
            lb = [2.6, 0.7, 17, 7.3, 7.3, 2.9, 5];
            ub = [3.6, 0.8, 28, 8.3, 8.3, 3.9, 5.5];
            numIneq = 11; numEq = 0;
            evalDetail = @(x) evalSpeedReducer(x, pf);

        case 6
            key = 'gear_train';
            titleStr = 'Gear Train Design';
            isPaper = true;
            lb = [12, 12, 12, 12];
            ub = [60, 60, 60, 60];
            numIneq = 0; numEq = 0;
            pf = 0;
            evalDetail = @(x) evalGearTrain(x);

        case 7
            key = 'rolling_element_bearing';
            titleStr = 'Rolling Element Bearing Design';
            isPaper = true;
            D = 160; d = 90;
            lb = [0.5*(D+d), 0.15*(D-d), 4, 0.515, 0.515, 0.4, 0.6, 0.3, 0.02, 0.6];
            ub = [0.6*(D+d), 0.45*(D-d), 50, 0.6, 0.6, 0.5, 0.7, 0.4, 0.1, 0.85];
            numIneq = 9; numEq = 0;
            evalDetail = @(x) evalRollingBearing(x, pf);

        case 8
            key = 'cantilever_beam';
            titleStr = 'Cantilever Beam Design';
            isPaper = true;
            lb = [0.01, 0.01, 0.01, 0.01, 0.01];
            ub = [100, 100, 100, 100, 100];
            numIneq = 1; numEq = 0;
            evalDetail = @(x) evalCantilever(x, pf);

        case 9
            key = 'multiple_disk_clutch_brake';
            titleStr = 'Multiple Disk Clutch Brake Design';
            isPaper = false;
            lb = [60, 90, 1, 600, 2];
            ub = [80, 110, 3, 1000, 9];
            numIneq = 8; numEq = 0;
            evalDetail = @(x) evalMultipleDisk(x, pf);

        case 10
            key = 'step_cone_pulley';
            titleStr = 'Step-Cone Pulley Design';
            isPaper = false;
            lb = [0, 0, 0, 0, 0];
            ub = [60, 60, 90, 90, 90];
            numIneq = 8; numEq = 3;
            evalDetail = @(x) evalStepConePulley(x, pf);

        case 11
            key = 'planetary_gear_train';
            titleStr = 'Planetary Gear Train Design';
            isPaper = true;
            lb = [17, 14, 14, 17, 14, 48, 1, 1, 1];
            ub = [96, 54, 51, 46, 51, 124, 6, 6, 3];
            numIneq = 10; numEq = 1;
            evalDetail = @(x) evalPlanetaryGearTrain(x, pf);

        case 12
            key = 'robot_gripper';
            titleStr = 'Robot Gripper Design';
            isPaper = true;
            lb = [10, 10, 100, 0, 10, 100, 1];
            ub = [150, 150, 200, 50, 150, 300, 3.14];
            numIneq = 7; numEq = 0;
            evalDetail = @(x) evalRobotGripper(x, pf);
    end

    dim = numel(lb);
    fobj = @(x) onlyFitness(evalDetail, x);
    info = struct( ...
        'id', id, ...
        'key', key, ...
        'title', titleStr, ...
        'isPaperProblem', isPaper, ...
        'numInequalityConstraints', numIneq, ...
        'numEqualityConstraints', numEq, ...
        'penaltyFactor', pf, ...
        'evalDetail', evalDetail);
end

function fit = onlyFitness(evalDetail, x)
    [~, ~, ~, ~, fit] = evalDetail(x);
end

function id = resolveProblemId(problemId)
    if isnumeric(problemId) && isscalar(problemId) && isfinite(problemId) && ...
            problemId == floor(problemId) && problemId >= 1 && problemId <= 12
        id = double(problemId);
        return;
    end
    if ischar(problemId) || isstring(problemId)
        s = lower(strtrim(char(problemId)));
        switch s
            case {'1', 'spring', 'tension_compression_spring', 'tc'}, id = 1; return;
            case {'2', 'pvd', 'pressure_vessel', 'pv'}, id = 2; return;
            case {'3', 'three_bar', 'three_bar_truss'}, id = 3; return;
            case {'4', 'welded_beam', 'wb'}, id = 4; return;
            case {'5', 'speed_reducer'}, id = 5; return;
            case {'6', 'gear_train', 'gt'}, id = 6; return;
            case {'7', 'rolling_element_bearing', 'reb'}, id = 7; return;
            case {'8', 'cantilever_beam', 'cb'}, id = 8; return;
            case {'9', 'multiple_disk', 'multiple_disk_clutch_brake'}, id = 9; return;
            case {'10', 'step_cone_pulley'}, id = 10; return;
            case {'11', 'planetary_gear_train', 'pgt'}, id = 11; return;
            case {'12', 'robot_gripper', 'rg'}, id = 12; return;
        end
    end
    error('SAWG:InvalidEngineeringProblem', 'Unsupported engineering problem identifier.');
end

function [f, g, h, penalty, fitness] = evalSpring(x, pf)
    x1 = x(1); x2 = x(2); x3 = x(3);
    f = (x3 + 2) * x2 * (x1^2);
    g = [ ...
        1 - ((x2^3) * x3) / (71785 * (x1^4)), ...
        (4 * (x2^2) - x1 * x2) / (12566 * (x2 * (x1^3) - (x1^4))) + 1 / (5108 * (x1^2)) - 1, ...
        1 - (140.45 * x1) / ((x2^2) * x3), ...
        ((x1 + x2) / 1.5) - 1];
    h = [];
    penalty = pf * (max(0, g(1))^2 + max(0, g(2))^2 + max(0, g(3))^2 + max(0, g(4))^2);
    fitness = f + penalty;
end

function [f, g, h, penalty, fitness] = evalPvd(x, pf)
    x1 = x(1); x2 = x(2); x3 = x(3); x4 = x(4);
    f = 0.6224 * x1 * x3 * x4 + 1.7781 * x2 * x3^2 + 3.1661 * x1^2 * x4 + 19.84 * x1^2 * x3;
    g = [ ...
        -x1 + 0.0193 * x3, ...
        -x2 + 0.00954 * x3, ...
        -pi * x3^2 * x4 - (4/3) * pi * x3^3 + 1296000, ...
        x4 - 240];
    h = [];
    penalty = pf * (max(0, g(1))^2 + max(0, g(2))^2 + max(0, g(3))^2 + max(0, g(4))^2);
    fitness = f + penalty;
end

function [f, g, h, penalty, fitness] = evalThreeBar(x, pf)
    l = 100; P = 2; q = 2;
    x1 = x(1); x2 = x(2);
    f = l * (2 * sqrt(2) * x1 + x2);
    g = [ ...
        P * (sqrt(2) * x1 + x2) / (sqrt(2) * x1^2 + 2 * x1 * x2) - q, ...
        P * x2 / (sqrt(2) * x1^2 + 2 * x1 * x2) - q, ...
        P / (sqrt(2) * x2 + x1) - q];
    h = [];
    penalty = pf * (max(0, g(1))^2 + max(0, g(2))^2 + max(0, g(3))^2);
    fitness = f + penalty;
end

function [f, g, h, penalty, fitness] = evalWeldedBeam(x, pf)
    P = 6000; L = 14; E = 30e6; G = 12e6;
    tmax = 13600; sigma_max = 30000; deta_max = 0.25;
    x1 = x(1); x2 = x(2); x3 = x(3); x4 = x(4);

    M = P * (L + 0.5 * x2);
    R = ((x2^2) / 4 + ((x1 + x3) / 2)^2)^0.5;
    J = 2 * ((sqrt(2) * x1 * x2) * ((x2^2) / 12 + ((x1 + x3) / 2)^2));
    sigma_x = 6 * P * L / (x4 * x3^2);
    deta_x = 4 * P * L^3 / ((E * x4) * (x3^3));
    p1 = (4.013 * E * ((x3^2) * (x4^6) / 36)^0.5) / (L^2);
    p2 = (x3 / (2 * L)) * (E / (4 * G))^0.5;
    Pc = p1 * (1 - p2);
    t_1 = P / (sqrt(2 * x1 * x2));
    t_2 = M * R / J;
    t = ((t_1)^2 + 2 * t_1 * t_2 * (x2 / (2 * R)) + (t_2)^2)^0.5;

    f = 1.10471 * (x1^2) * x2 + 0.04811 * x3 * x4 * (14 + x2);
    g = [t - tmax, sigma_x - sigma_max, deta_x - deta_max, x1 - x4, P - Pc, 0.125 - x1, f - 5];
    h = [];
    penalty = pf * sum(max(0, g) .^ 2);
    fitness = f + penalty;
end

function [f, g, h, penalty, fitness] = evalSpeedReducer(x, pf)
    x1 = x(1); x2 = x(2); x3 = x(3); x4 = x(4); x5 = x(5); x6 = x(6); x7 = x(7);
    f = 0.7854 * x1 * x2^2 * (3.3333 * x3^2 + 14.9334 * x3 - 43.0934) ...
        - 1.508 * x1 * (x6^2 + x7^2) + 7.4777 * (x6^3 + x7^3) + 0.7854 * (x4 * x6^2 + x5 * x7^2);
    g = [ ...
        (27 / (x1 * x2^2 * x3)) - 1, ...
        (397.5 / (x1 * x2^2 * x3^2)) - 1, ...
        (1.93 * x4^3 / (x2 * x3 * x6^4)) - 1, ...
        (1.93 * x5^3 / (x2 * x3 * x7^4)) - 1, ...
        (1 / (110 * x6^3)) * (((745 * x4 / (x2 * x3))^2 + 16.9 * 1e6)^0.5) - 1, ...
        (1 / (85 * x7^3)) * (((745 * x5 / (x2 * x3))^2 + 157.5 * 1e6)^0.5) - 1, ...
        (x2 * x3 / 40) - 1, ...
        (5 * x2 / x1) - 1, ...
        (x1 / (12 * x2)) - 1, ...
        ((1.5 * x6 + 1.9) / x4) - 1, ...
        ((1.1 * x7 + 1.9) / x5) - 1];
    h = [];
    penalty = pf * sum(max(0, g) .^ 2);
    fitness = f + penalty;
end

function [f, g, h, penalty, fitness] = evalGearTrain(x)
    x = round(x);
    f = (1 / 6.931 - (x(2) * x(3) / (x(1) * x(4))))^2;
    g = [];
    h = [];
    penalty = 0;
    fitness = f;
end

function [f, g, h, penalty, fitness] = evalRollingBearing(x, pf)
    D = 160; d = 90; Bw = 30;
    Dm = x(1); Db = x(2); Z = round(x(3)); fi = x(4); f0 = x(5);
    KDmin = x(6); KDmax = x(7); ep = x(8); ee = x(9); xi = x(10);

    T = D - d - 2 * Db;
    phio = 2 * pi - acos(((((D - d) / 2) - 3 * (T / 4))^2 + (D / 2 - T / 4 - Db)^2 - (d / 2 + T / 4)^2) ...
        / (2 * ((D - d) / 2 - 3 * (T / 4)) * (D / 2 - T / 4 - Db)));

    g = [ ...
        1 + phio / (2 * asin(Db / Dm)) - Z, ...
        -2 * Db + KDmin * (D - d), ...
        -KDmax * (D - d) + 2 * Db, ...
        xi * Bw - Db, ...
        -Dm + 0.5 * (D + d), ...
        -(0.5 + ee) * (D + d) + Dm, ...
        -0.5 * (D - Dm - Db) + ep * Db, ...
        0.515 - fi, ...
        0.515 - f0];
    h = [];
    penalty = pf * sum(g(g > 0) .^ 2);

    gama = Db / Dm;
    fc = 37.91 * ((1 + (1.04 * ((1 - gama / 1 + gama)^1.72) * ((fi * (2 * f0 - 1) / f0 * ...
        (2 * fi - 1))^0.41))^(10/3))^-0.3) * ((gama^0.3 * (1 - gama)^1.39) / ...
        (1 + gama)^(1/3)) * (2 * fi / (2 * fi - 1))^0.41;
    if Db <= 25.4
        f = -fc * Z^(2/3) * Db^1.8;
    else
        f = -3.647 * fc * Z^(2/3) * Db^1.4;
    end
    fitness = f + penalty;
end

function [f, g, h, penalty, fitness] = evalCantilever(x, pf)
    g = 61 / x(1)^3 + 37 / x(2)^3 + 19 / x(3)^3 + 7 / x(4)^3 + 1 / x(5)^3 - 1;
    h = [];
    penalty = pf * sum(g(g > 0) .^ 2);
    f = 0.0624 * sum(x);
    fitness = f + penalty;
end

function [f, g, h, penalty, fitness] = evalMultipleDisk(x, pf)
    x = round(x);
    Mf = 3; Ms = 40; Iz = 55; n = 250; Tmax = 15; s = 1.5; delta = 0.5;
    Vsrmax = 10; rho = 0.0000078; pmax = 1; mu = 0.5; Lmax = 30; delR = 20;
    Mh = 2 / 3 * mu * x(4) * x(5) * (x(2)^3 - x(1)^3) / (x(2)^2 - x(1)^2);
    Prz = x(4) / (pi * (x(2)^2 - x(1)^2));
    Vsr = (2 * pi * n / 90) * (x(2)^3 - x(1)^3) / (x(2)^2 - x(1)^2);
    T = (Iz * pi * n / 30) / (Mh + Mf);
    g = [ ...
        -x(2) + x(1) + delR, ...
        (x(5) + 1) * (x(3) + delta) - Lmax, ...
        Prz - pmax, ...
        Prz * Vsr - pmax * Vsrmax, ...
        Vsr - Vsrmax, ...
        T - Tmax, ...
        s * Ms - Mh, ...
        -T];
    h = [];
    penalty = pf * sum(g(g > 0) .^ 2);
    f = pi * (x(2)^2 - x(1)^2) * x(3) * (x(5) + 1) * rho;
    fitness = f + penalty;
end

function [f, g, h, penalty, fitness] = evalStepConePulley(x, pf)
    d1 = x(1)*1e-3; d2 = x(2)*1e-3; d3 = x(3)*1e-3; d4 = x(4)*1e-3; w = x(5)*1e-3;
    N = 350; N1 = 750; N2 = 450; N3 = 250; N4 = 150;
    rho = 7200; a = 3; mu = 0.35; s = 1.75*1e6; t = 8*1e-3;

    C1 = pi*d1/2*(1+N1/N)+(N1/N-1)^2*d1^2/(4*a)+2*a;
    C2 = pi*d2/2*(1+N2/N)+(N2/N-1)^2*d2^2/(4*a)+2*a;
    C3 = pi*d3/2*(1+N3/N)+(N3/N-1)^2*d3^2/(4*a)+2*a;
    C4 = pi*d4/2*(1+N4/N)+(N4/N-1)^2*d4^2/(4*a)+2*a;
    R1 = exp(mu*(pi-2*asin((N1/N-1)*d1/(2*a))));
    R2 = exp(mu*(pi-2*asin((N2/N-1)*d2/(2*a))));
    R3 = exp(mu*(pi-2*asin((N3/N-1)*d3/(2*a))));
    R4 = exp(mu*(pi-2*asin((N4/N-1)*d4/(2*a))));
    P1 = s*t*w*(1-exp(-mu*(pi-2*asin((N1/N-1)*d1/(2*a)))))*pi*d1*N1/60;
    P2 = s*t*w*(1-exp(-mu*(pi-2*asin((N2/N-1)*d2/(2*a)))))*pi*d2*N2/60;
    P3 = s*t*w*(1-exp(-mu*(pi-2*asin((N3/N-1)*d3/(2*a)))))*pi*d3*N3/60;
    P4 = s*t*w*(1-exp(-mu*(pi-2*asin((N4/N-1)*d4/(2*a)))))*pi*d4*N4/60;

    g = [-R1+2, -R2+2, -R3+2, -R4+2, ...
         -P1+(0.75*745.6998), -P2+(0.75*745.6998), -P3+(0.75*745.6998), -P4+(0.75*745.6998)];
    h = [C1 - C2, C1 - C3, C1 - C4];
    penalty = pf * (sum(g(g > 0) .^ 2) + sum(h(h ~= 0) .^ 2));
    f = rho*w*pi/4*(d1^2*(1+(N1/N)^2)+d2^2*(1+(N2/N)^2)+d3^2*(1+(N3/N)^2)+d4^2*(1+(N4/N)^2));
    fitness = f + penalty;
end

function [f, g, h, penalty, fitness] = evalPlanetaryGearTrain(x, pf)
    x = round(x);
    P_id = [3, 4, 5];
    m_id = [1.75, 2, 2.25, 2.5, 2.75, 3.0];
    N1 = x(1); N2 = x(2); N3 = x(3); N4 = x(4); N5 = x(5); N6 = x(6);
    m1 = m_id(x(7)); m2 = m_id(x(8)); p = P_id(x(9));

    i1 = N6 / N4; i01 = 3.11;
    i2 = N6 * (N1 .* N3 + N2 * N4) / (N1 * N3 * (N6 + N4)); i02 = 1.84;
    iR = -(N2 * N6 / (N1 * N3)); i0R = -3.11;
    f = max([abs(i1 - i01), abs(i2 - i02), abs(iR - i0R)]);

    Dmax = 220; delta22 = 0.5; delta33 = 0.5; delta55 = 0.5;
    delta35 = 0.5; delta34 = 0.5; delta56 = 0.5;
    beta = real(acos(((N6 - N3)^2 + (N4 + N5)^2 - (N3 + N5)^2) / (2 * (N6 - N3) * (N4 + N5))));

    g = [ ...
        m2 * (N6 + 2.5) - Dmax, ...
        m1 * (N1 + N2) + m1 * (N2 + 2) - Dmax, ...
        m2 * (N4 + N5) + m2 * (N5 + 2) - Dmax, ...
        abs(m1 * (N1 + N2) - m2 * (N6 - N3)) - m1 - m2, ...
        -(N1 + N2) * sin(pi / p) + N2 + 2 + delta22, ...
        -(N6 - N3) * sin(pi / p) + N3 + 2 + delta33, ...
        -(N4 + N5) * sin(pi / p) + N5 + 2 + delta55, ...
        (N3 + N5 + 2 + delta35)^2 - (N6 - N3)^2 - (N4 + N5)^2 + 2 * (N6 - N3) * (N4 + N5) * cos(2 * pi / p - beta), ...
        N4 - N6 + 2 * N5 + 2 * delta56 + 4, ...
        2 * N3 - N6 + 2 * delta34 + 4];
    hRaw = (N6 - N4) / p;
    hViol = (rem(N6 - N4, p) ~= 0) * hRaw;
    h = hViol;
    penalty = pf * (sum(g(g > 0) .^ 2) + sum(hViol(hViol ~= 0) .^ 2));
    fitness = f + penalty;
end

function [f, g, h, penalty, fitness] = evalRobotGripper(x, pf)
    a = x(1); b = x(2); c = x(3); e = x(4); l = x(6);
    Ymin = 50; Ymax = 100; YG = 150; Zmax = 100;

    fhd1 = @(z) robotGripperForce(x, z, 2);
    fhd2 = @(z) -robotGripperForce(x, z, 2);
    options = optimset('Display', 'off');
    [~, fit1] = fminbnd(fhd1, 0, Zmax, options);
    [~, fit2] = fminbnd(fhd2, 0, Zmax, options);
    f = -fit2 - fit1;

    g = [ ...
        -Ymin + robotGripperForce(x, Zmax, 1), ...
        -robotGripperForce(x, Zmax, 1), ...
        Ymax - robotGripperForce(x, 0, 1), ...
        robotGripperForce(x, 0, 1) - YG, ...
        l^2 + e^2 - (a + b)^2, ...
        b^2 - (a - e)^2 - (l - Zmax)^2, ...
        Zmax - l];
    h = [];
    penalty = pf * sum(g(g > 0) .^ 2);
    fitness = f + penalty;
end

function out = robotGripperForce(x, z, flag)
    a = x(1); b = x(2); c = x(3); e = x(4); ff = x(5); l = x(6); delta = x(7);
    P = 100;
    g = sqrt(e^2 + (z - l)^2);
    phio = atan(e / (l - z));
    alpha = acos((a^2 + g^2 - b^2) / (2 * a * g)) + phio;
    beta = acos((b^2 + g^2 - a^2) / (2 * b * g)) - phio;
    if flag == 1
        out = real(2 * (ff + e + c * sin(beta + delta)));
    else
        out = real(P * b * sin(alpha + beta) / (2 * c * cos(alpha)));
    end
end
