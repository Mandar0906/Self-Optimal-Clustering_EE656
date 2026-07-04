function [bestFactor, history, bestBaseResult] = optimize_beta_lagrange(X, M, maxIterations)
%OPTIMIZE_BETA_LAGRANGE

if nargin < 3 || isempty(maxIterations)
    maxIterations = 10;
end

factor = ones(1, M);

history.iteration = (1:maxIterations).';
history.betaUsed = nan(maxIterations, M);
history.betaNext = nan(maxIterations, M);
history.delta = nan(maxIterations, M);
history.clusterSilhouette = nan(maxIterations, M);
history.GSI = nan(maxIterations, 1);
history.PI = nan(maxIterations, 1);
history.SI = nan(maxIterations, 1);
history.DI = nan(maxIterations, 1);
history.eta = nan(maxIterations, 1);
history.rootStatus = cell(maxIterations, 1);
history.results = cell(maxIterations, 1);

for iter = 1:maxIterations
    baseResult = imc_core(X, M, factor, 1, 'SOC-iteration');
    metrics = compute_all_metrics(X, baseResult.labels, baseResult.centers_rgb, M);
    GSI = metrics.GSI;
    clusterS = metrics.clusterSilhouette;
    sampleS = metrics.sampleSilhouette;

    history.betaUsed(iter, :) = factor;
    history.delta(iter, :) = baseResult.delta;
    history.clusterSilhouette(iter, :) = clusterS;
    history.GSI(iter) = GSI;
    history.PI(iter) = metrics.PI;
    history.SI(iter) = metrics.SI;
    history.DI(iter) = metrics.DI;
    baseResult.sampleSilhouette = sampleS;
    baseResult.clusterSilhouette = clusterS;
    baseResult.GSI = GSI;
    history.results{iter} = baseResult;

    valid = isfinite(baseResult.delta) & baseResult.delta > eps & ...
        isfinite(clusterS) & baseResult.clusterSizes > 0;

    roundedDelta = round(baseResult.delta(valid) * 1e12) / 1e12;
    if nnz(valid) < 2 || numel(unique(roundedDelta)) < 2
        eta = finite_mean(baseResult.delta(valid));
        if ~isfinite(eta) || eta <= eps
            eta = max(baseResult.delta);
        end
        history.rootStatus{iter} = 'insufficient distinct delta values';
    else
        coeff = lagrange_polynomial(baseResult.delta(valid), clusterS(valid));
        coeffForUnity = coeff;
        coeffForUnity(end) = coeffForUnity(end) - 1;
        rootsCandidate = roots(coeffForUnity);

        realRoots = rootsCandidate(abs(imag(rootsCandidate)) < 1e-7);
        realRoots = real(realRoots);
        realRoots = realRoots(isfinite(realRoots) & realRoots > eps);

        if isempty(realRoots)
            eta = finite_mean(baseResult.delta(valid));
            history.rootStatus{iter} = 'no positive real root';
        else
            score = abs(polyval(coeff, realRoots) - 1);
            [~, bestRootIdx] = min(score);
            eta = abs(realRoots(bestRootIdx));
            history.rootStatus{iter} = 'positive real root selected';
        end
    end

    if ~isfinite(eta) || eta <= eps
        eta = eps;
    end
    history.eta(iter) = eta;

    nextFactor = eta ./ max(baseResult.delta, eps);
    nextFactor(~isfinite(nextFactor)) = 1;
    nextFactor = max(nextFactor, eps);
    nextFactor = min(nextFactor, 1e4);

    history.betaNext(iter, :) = nextFactor;
    factor = nextFactor;
end

[~, bestIteration] = max(history.GSI);
if isempty(bestIteration) || ~isfinite(bestIteration)
    bestIteration = 1;
end

bestFactor = history.betaUsed(bestIteration, :);
bestBaseResult = history.results{bestIteration};
history.bestIteration = bestIteration;
history.bestFactor = bestFactor;
end

function m = finite_mean(values)
values = values(isfinite(values));
if isempty(values)
    m = NaN;
else
    m = mean(values);
end
end
