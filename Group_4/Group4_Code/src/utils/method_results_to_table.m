function T = method_results_to_table(imageName, methodResults, optimumK)
% Converts method results into table rows.

n = numel(methodResults);
Image = cell(n, 1);
Method = cell(n, 1);
OptimumK = zeros(n, 1);
GSI = zeros(n, 1);
PI = zeros(n, 1);
SI = zeros(n, 1);
DI = zeros(n, 1);

for i = 1:n
    r = methodResults{i};
    Image{i} = imageName;
    Method{i} = r.method;
    OptimumK(i) = optimumK;
    GSI(i) = r.metrics.GSI;
    PI(i) = r.metrics.PI;
    SI(i) = r.metrics.SI;
    DI(i) = r.metrics.DI;
end

T = table(Image, Method, OptimumK, GSI, PI, SI, DI);
end
