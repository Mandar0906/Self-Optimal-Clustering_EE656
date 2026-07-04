function segImg = reconstruct_segmented_image(labels, centers, imageSize)
% Rebuilds a segmented RGB image from labels.

labels = labels(:);
centers = double(centers);
k = size(centers, 1);
centers = max(0, min(255, centers));

labels(~isfinite(labels)) = 1;
labels = max(1, min(k, round(labels)));
pixels = centers(labels, :);

segImg = uint8(reshape(pixels, imageSize(1), imageSize(2), imageSize(3)));
end
