function result = imc_core(X, M, factor, alpha, methodName)
% IMC_CORE Shared reduced-dataset mountain clustering core.
% alpha = 1 implements IMC-1 style threshold.
% alpha = M/(M+1) implements the IMC-2 heuristic threshold multiplier

if nargin < 3 || isempty(factor)
    factor = ones(1, M);
end
if nargin < 4 || isempty(alpha)
    alpha = 1;
end
if nargin < 5 || isempty(methodName)
    methodName = 'IMC';
end

X = double(X);
[n, dim] = size(X);
[U, xmin, xmax] = normalize_for_imc(X);

factor = factor(:).';
if numel(factor) < M
    factor = [factor, ones(1, M - numel(factor))];
end

remainingIdx = (1:n).';
remainingU = U;
labels = zeros(n, 1);
clusterMembers = cell(M, 1);
centersNorm = zeros(M, dim);
delta = zeros(1, M);
potentialsMax = zeros(1, M);

for m = 1:M
    if isempty(remainingIdx)
        break;
    end

    rawRemaining = X(remainingIdx, :);
    denom = sum(rawRemaining, 2);
    ratio = zeros(size(denom));
    valid = denom ~= 0;
    ratio(valid) = min(rawRemaining(valid, :), [], 2) ./ denom(valid);

    delta(m) = alpha * factor(m) * (sum(ratio) / (2 * numel(remainingIdx)));
    if ~isfinite(delta(m)) || delta(m) <= eps
        delta(m) = eps;
    end

    P = mountain_potential(remainingU, delta(m));
    [potentialsMax(m), localCenterIdx] = max(P);
    centersNorm(m, :) = remainingU(localCenterIdx, :);

    squaredDistance = sum((remainingU - centersNorm(m, :)).^2, 2);
    assignedLocal = squaredDistance <= delta(m);
    if ~any(assignedLocal)
        assignedLocal(localCenterIdx) = true;
    end

    assignedOriginalIdx = remainingIdx(assignedLocal);
    labels(assignedOriginalIdx) = m;
    clusterMembers{m} = assignedOriginalIdx;

    remainingIdx = remainingIdx(~assignedLocal);
    remainingU = remainingU(~assignedLocal, :);
end

formed = find(~cellfun(@isempty, clusterMembers));
if isempty(formed)
    labels(:) = 1;
    clusterMembers{1} = (1:n).';
    formed = 1;
    centersNorm(1, :) = mean(U, 1);
end

% distribute leftover samples to nearest formed cluster center.
if any(labels == 0)
    unassigned = find(labels == 0);
    formedCenters = centersNorm(formed, :);
    D = pdist2(U(unassigned, :), formedCenters, 'euclidean');
    [~, nearest] = min(D, [], 2);
    labels(unassigned) = formed(nearest);
    for i = 1:numel(unassigned)
        c = labels(unassigned(i));
        clusterMembers{c} = [clusterMembers{c}; unassigned(i)];
    end
end

centersRgb = cluster_centers_from_labels(X, labels, M);
part = zeros(n, M);
for i = 1:n
    part(i, labels(i)) = 1;
end

dd = zeros(n, M);
for m = 1:M
    if any(labels == m)
        dd(:, m) = sum((U - centersNorm(m, :)).^2, 2);
    else
        dd(:, m) = inf;
    end
end

clusterSizes = zeros(1, M);
for m = 1:M
    clusterSizes(m) = sum(labels == m);
end

result.labels = labels;
result.idx = labels;
result.method = methodName;
result.centers_norm = centersNorm;
result.centers_rgb = centersRgb;
result.delta = delta;
result.d1 = delta;
result.factor = factor(1:M);
result.alpha = alpha;
result.clusterMembers = clusterMembers;
result.clusterSizes = clusterSizes;
result.part = part;
result.dd = dd;
result.U = U;
result.X = X;
result.xmin = xmin;
result.xmax = xmax;
result.potentialsMax = potentialsMax;
result.n = n;
result.k = M;
end

function [U, xmin, xmax] = normalize_for_imc(X)
% Implements SOC paper Section III-A, Step 1.

xmin = min(X, [], 1);
xmax = max(X, [], 1);
den = xmax - xmin;
den(den == 0) = 1;
U = (X - xmin) ./ den;
end

function P = mountain_potential(U, delta)
% Mountain potential equation 

numPoints = size(U, 1);
P = zeros(numPoints, 1);
chunkSize = 1200;
den = delta^2;
if den <= eps
    den = eps;
end

allSq = sum(U.^2, 2).';
for first = 1:chunkSize:numPoints
    last = min(numPoints, first + chunkSize - 1);
    Q = sum(U(first:last, :).^2, 2);
    D2 = Q + allSq - 2 * (U(first:last, :) * U.');
    D2(D2 < 0) = 0;
    P(first:last) = sum(exp(-D2 ./ den), 2);
end
end
