function data = prepare_image_data(imagePath)
%PREPARE_IMAGE_DATA Loads an RGB image and creates pixel feature data.

img = imread(imagePath);
img = imresize(img, [250 250]);
if ndims(img) == 2
    img = repmat(img, 1, 1, 3);
end
if size(img, 3) > 3
    img = img(:, :, 1:3);
end
if ~isa(img, 'uint8')
    if isfloat(img)
        if max(img(:)) <= 1
            img = uint8(max(0, min(1, img)) * 255);
        else
            img = uint8(max(0, min(255, img)));
        end
    else
        img = uint8(img);
    end
end

imageSize = size(img);
X = double(reshape(img, [], imageSize(3)));
[U, xmin, xmax] = normalize_rgb_features(X);

data.imagePath = imagePath;
data.image = img;
data.X = X;
data.U = U;
data.imageSize = imageSize;
data.xmin = xmin;
data.xmax = xmax;
end

function [U, xmin, xmax] = normalize_rgb_features(X)
% Implements SOC paper Section III-A, Step 1.

xmin = min(X, [], 1);
xmax = max(X, [], 1);
den = xmax - xmin;
den(den == 0) = 1;
U = (X - xmin) ./ den;
end
