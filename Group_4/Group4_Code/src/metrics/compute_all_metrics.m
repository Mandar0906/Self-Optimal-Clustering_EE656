function metrics = compute_all_metrics(X, labels, centers, M)
%COMPUTE_ALL_METRICS Computes the paper metrics GSI, PI, SI, and DI.

X = double(X);
labels = labels(:);
centers = double(centers);

[GSI, clusterS, sampleS] = global_silhouette_index_local(X, labels, M);

metrics.GSI = GSI;
metrics.PI = partition_index_local(X, labels, centers, M);
metrics.SI = separation_index_local(X, labels, centers, M);
metrics.DI = dunn_index_local(X, labels, centers, M);
metrics.clusterSilhouette = clusterS;
metrics.sampleSilhouette = sampleS;
end

function [GSI, clusterS, sampleS] = global_silhouette_index_local(X, labels, M)
% SOC paper Eqs. (15)-(17), using MATLAB's silhouette().

if numel(unique(labels)) < 2
    sampleS = zeros(size(labels));
else
    fig = figure('Visible', 'off', 'Color', 'w', 'InvertHardcopy', 'off');
    sampleS = silhouette(X, labels);
    if ishandle(fig)
        close(fig);
    end
end

clusterS = nan(1, M);
for m = 1:M
    idx = labels == m;
    if any(idx)
        clusterS(m) = mean(sampleS(idx));
    end
end

valid = isfinite(clusterS);
if any(valid)
    GSI = mean(clusterS(valid));
else
    GSI = NaN;
end
end

function PI = partition_index_local(X, labels, centers, M)
% SOC paper Eq. (18), adapted for hard memberships.

PI = 0;
for m = 1:M
    members = X(labels == m, :);
    Nm = size(members, 1);
    if Nm == 0
        continue;
    end
    within = sum(sum((members - centers(m, :)).^2, 2));
    centerDistances = sum((centers - centers(m, :)).^2, 2);
    centerDistances(m) = 0;
    denom = Nm * sum(centerDistances);
    if denom <= eps
        PI = PI + inf;
    else
        PI = PI + within / denom;
    end
end
end

function SI = separation_index_local(X, labels, centers, M)
% SOC paper Eq. (19), adapted for hard memberships.

n = size(X, 1);
inertia = 0;
for m = 1:M
    members = X(labels == m, :);
    if ~isempty(members)
        inertia = inertia + sum(sum((members - centers(m, :)).^2, 2));
    end
end

D2 = pdist2(centers, centers, 'euclidean').^2;
D2(1:M+1:end) = inf;
minSep = min(D2(:));

if ~isfinite(minSep) || minSep <= eps
    SI = NaN;
else
    SI = inertia / (n * minSep);
end
end

function DI = dunn_index_local(X, labels, centers, M)
% SOC paper Eqs. (20)-(24).

maxDiameter = 0;
for m = 1:M
    members = X(labels == m, :);
    if size(members, 1) >= 2
        maxDiameter = max(maxDiameter, max(pdist(members)));
    end
end
if maxDiameter <= eps
    maxDiameter = eps;
end

minInter = inf;
for m = 1:M
    Xm = X(labels == m, :);
    if isempty(Xm)
        continue;
    end
    for k = m+1:M
        Xk = X(labels == k, :);
        if isempty(Xk)
            continue;
        end
        d1 = pdist2(Xm, centers(k, :), 'euclidean');
        d2 = pdist2(Xk, centers(m, :), 'euclidean');
        centroidLinkage = (sum(d1) + sum(d2)) / (size(Xm, 1) + size(Xk, 1));
        minInter = min(minInter, centroidLinkage);
    end
end

if ~isfinite(minInter)
    DI = NaN;
else
    DI = minInter / maxDiameter;
end
end
