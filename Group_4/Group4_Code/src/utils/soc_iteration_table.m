function T = soc_iteration_table(history)

iterations = history.iteration;
T = table(iterations, history.GSI, history.PI, history.SI, history.DI, history.eta, ...
    'VariableNames', {'Iteration', 'GSI', 'PI', 'SI', 'DI', 'Eta'});

for m = 1:size(history.delta, 2)
    T.(sprintf('Delta_%d', m)) = history.delta(:, m);
end
for m = 1:size(history.clusterSilhouette, 2)
    T.(sprintf('Silhouette_%d', m)) = history.clusterSilhouette(:, m);
end
for m = 1:size(history.betaUsed, 2)
    T.(sprintf('BetaUsed_%d', m)) = history.betaUsed(:, m);
end
for m = 1:size(history.betaNext, 2)
    T.(sprintf('BetaNext_%d', m)) = history.betaNext(:, m);
end
end
