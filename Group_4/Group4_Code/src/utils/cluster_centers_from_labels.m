function centers = cluster_centers_from_labels(X, labels, k)
% Mean RGB center for each hard cluster.

X = double(X);
labels = labels(:);
centers = zeros(k, size(X, 2));
globalMean = mean(X, 1);

for c = 1:k
    members = X(labels == c, :);
    if isempty(members)
        centers(c, :) = globalMean;
    else
        centers(c, :) = mean(members, 1);
    end
end
end
