function plot_gsi_vs_clusters(clusterRange, gsiValues, plotTitle, outPath, labels)
%PLOT_GSI_VS_CLUSTERS Saves GSI vs number-of-clusters plot.

fig = figure('Visible', 'off', 'Color', 'w', 'InvertHardcopy', 'off');
hold on;

if ismatrix(gsiValues) && size(gsiValues, 2) > 1
    for j = 1:size(gsiValues, 2)
        plot(clusterRange, gsiValues(:, j), 'o-', 'LineWidth', 1.6);
    end
    if nargin >= 5 && ~isempty(labels)
        lgd = legend(labels, 'Location', 'best');
        set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.25 0.25 0.25]);
    end
else
    plot(clusterRange, gsiValues(:), 'o-', 'LineWidth', 1.6, 'MarkerSize', 6);
end

grid on;
style_plot_axes(gca);
xlabel('Number of Clusters (k)', 'Color', 'k');
ylabel('Global Silhouette Index', 'Color', 'k');
title(plotTitle, 'Color', 'k', 'FontWeight', 'bold');
hold off;
saveas(fig, outPath);
close(fig);
fprintf('Saved plot: %s\n', outPath);
end

function style_plot_axes(ax)
set(ax, ...
    'Color', 'w', ...
    'XColor', 'k', ...
    'YColor', 'k', ...
    'GridColor', [0.72 0.72 0.72], ...
    'MinorGridColor', [0.86 0.86 0.86], ...
    'LineWidth', 0.8, ...
    'FontSize', 11);
end
