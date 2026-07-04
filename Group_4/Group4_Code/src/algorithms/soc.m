function result = soc(X, M, maxIterations)
%SOC Self-Optimal Clustering from the SOC paper.

if nargin < 3 || isempty(maxIterations)
    maxIterations = 10;
end

[bestFactor, history, bestBaseResult] = optimize_beta_lagrange(X, M, maxIterations);

% The paper selects beta from the best GSI iteration and repeats clustering.
finalBase = imc_core(X, M, bestFactor, 1, 'SOC');
metrics = compute_all_metrics(X, finalBase.labels, finalBase.centers_rgb, M);

result = finalBase;
result.method = 'SOC';
result.bestFactor = bestFactor;
result.optimizationHistory = history;
result.optimizationBestBaseResult = bestBaseResult;
result.GSI = metrics.GSI;
result.clusterSilhouette = metrics.clusterSilhouette;
result.sampleSilhouette = metrics.sampleSilhouette;
result.metrics = metrics;
end
