function coeff = lagrange_polynomial(x, y)
% Coefficients of Lagrange interpolation polynomial.
% Returns coefficients in MATLAB polyval order.

x = x(:).';
y = y(:).';

if numel(x) ~= numel(y)
    error('lagrange_polynomial:SizeMismatch', 'x and y must have the same length.');
end

[xUnique, ia] = unique(x, 'stable');
yUnique = y(ia);
x = xUnique;
y = yUnique;

n = numel(x);
if n == 0
    coeff = 0;
    return;
end

coeff = zeros(1, n);
for i = 1:n
    basisRoots = x((1:n) ~= i);
    p = poly(basisRoots);
    denom = polyval(p, x(i));
    if abs(denom) < eps
        continue;
    end
    coeff = coeff + y(i) * (p ./ denom);
end
end
