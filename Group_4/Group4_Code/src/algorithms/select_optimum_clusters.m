function selection = select_optimum_clusters(X, clusterRange, methodName, maxIterations)
%SELECT_OPTIMUM_CLUSTERS

if nargin < 3 || isempty(methodName)
    methodName = 'imc1';
end
if nargin < 4 || isempty(maxIterations)
    maxIterations = 10;
end

GSI = zeros(numel(clusterRange), 1);
results = cell(numel(clusterRange), 1);

for i = 1:numel(clusterRange)
    k = clusterRange(i);
    normalizedMethod = lower(methodName);
    if strcmp(normalizedMethod, 'soc')
        r = soc(X, k, maxIterations);
    elseif strcmp(normalizedMethod, 'imc2')
        r = imc_core(X, k, ones(1, k), k / (k + 1), 'IMC-2');
    elseif strcmp(normalizedMethod, 'imc1')
        r = imc_core(X, k, ones(1, k), 1, 'IMC-1');
    else
        error('select_optimum_clusters:UnknownMethod', ...
            'Unknown optimum-cluster method: %s', methodName);
    end
    metrics = compute_all_metrics(X, r.labels, r.centers_rgb, k);
    GSI(i) = metrics.GSI;
    results{i} = r;
end

[bestGSI, idx] = max(GSI);
selection.clusterRange = clusterRange(:);
selection.GSI = GSI;
selection.optimumK = clusterRange(idx);
selection.bestGSI = bestGSI;
selection.results = results;
selection.methodName = methodName;
end
