function methodResults = run_all_methods(X, M, maxIterations)
%RUN_ALL_METHODS Runs paper comparison methods using MATLAB built-ins.

if nargin < 3 || isempty(maxIterations)
    maxIterations = 10;
end

X = double(X);
methodResults = {};

% K-means baseline.
labels = kmeans(X, M, 'Replicates', 5, 'MaxIter', 300, 'Display', 'off');
r = make_result('KMeans', X, labels, cluster_centers_from_labels(X, labels, M), M);
methodResults{end + 1} = r; %#ok<AGROW>

% Fuzzy C-means baseline. Requires Fuzzy Logic Toolbox.
[centers, U] = fcm(X, M);
[~, labels] = max(U, [], 1);
r = make_result('FCM', X, labels(:), centers, M);
r.membership = U;
methodResults{end + 1} = r; %#ok<AGROW>

% K-medoid baseline.
[labels, centers] = kmedoids(X, M, 'Replicates', 3);
r = make_result('KMedoid', X, labels, centers, M);
methodResults{end + 1} = r; %#ok<AGROW>

% IMC-1 baseline.
r = imc_core(X, M, ones(1, M), 1, 'IMC-1');
r.metrics = compute_all_metrics(X, r.labels, r.centers_rgb, M);
methodResults{end + 1} = r; %#ok<AGROW>

% IMC-2 baseline.
r = imc_core(X, M, ones(1, M), M / (M + 1), 'IMC-2');
r.metrics = compute_all_metrics(X, r.labels, r.centers_rgb, M);
methodResults{end + 1} = r; %#ok<AGROW>

% SOC proposed method.
methodResults{end + 1} = soc(X, M, maxIterations); %#ok<AGROW>
end

function result = make_result(methodName, X, labels, centers, M)
labels = labels(:);
result.method = methodName;
result.labels = labels;
result.centers_rgb = double(centers);
result.metrics = compute_all_metrics(X, labels, result.centers_rgb, M);
end
