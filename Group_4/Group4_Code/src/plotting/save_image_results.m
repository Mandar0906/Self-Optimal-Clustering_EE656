function save_image_results(cfg, imageName, img, methodResults, selection)
%SAVE_IMAGE_RESULTS Saves all plots/images for one input image.

safeName = safe_filename(imageName);
imageSize = size(img);

for i = 1:numel(methodResults)
    r = methodResults{i};
    segImg = reconstruct_segmented_image(r.labels, r.centers_rgb, imageSize);
    outPath = fullfile(cfg.segmentedDir, sprintf('%s_%s.png', safeName, safe_filename(r.method)));
    imwrite(segImg, outPath);
end

save_segmented_grid(imageName, img, methodResults, ...
    fullfile(cfg.plotDir, sprintf('segmented_grid_%s.png', safeName)));

plot_gsi_vs_clusters(selection.clusterRange, selection.GSI, ...
    sprintf('GSI vs Number of Clusters for %s', imageName), ...
    fullfile(cfg.plotDir, sprintf('gsi_vs_clusters_%s.png', safeName)));

socIndex = find(strcmp(cellfun(@(r) r.method, methodResults, 'UniformOutput', false), 'SOC'), 1);
if isempty(socIndex)
    return;
end

history = methodResults{socIndex}.optimizationHistory;
plot_iteration_curve(history.iteration, history.GSI, 'GSI', ...
    sprintf('SOC GSI vs Iteration for %s', imageName), ...
    fullfile(cfg.plotDir, sprintf('soc_gsi_vs_iteration_%s.png', safeName)));

plot_iteration_curve(history.iteration, history.PI, 'PI', ...
    sprintf('SOC PI vs Iteration for %s', imageName), ...
    fullfile(cfg.plotDir, sprintf('soc_pi_vs_iteration_%s.png', safeName)));

plot_iteration_curve(history.iteration, history.SI, 'SI', ...
    sprintf('SOC SI vs Iteration for %s', imageName), ...
    fullfile(cfg.plotDir, sprintf('soc_si_vs_iteration_%s.png', safeName)));

plot_matrix_curve(history.iteration, history.delta, 'Threshold delta_m', ...
    sprintf('SOC Thresholds vs Iteration for %s', imageName), ...
    fullfile(cfg.plotDir, sprintf('soc_delta_vs_iteration_%s.png', safeName)), 'delta');

plot_matrix_curve(history.iteration, history.betaUsed, 'Optimizing factor beta_m', ...
    sprintf('SOC Beta vs Iteration for %s', imageName), ...
    fullfile(cfg.plotDir, sprintf('soc_beta_vs_iteration_%s.png', safeName)), 'beta');

plot_iteration_curve(history.iteration, history.eta, 'Eta', ...
    sprintf('SOC Eta vs Iteration for %s', imageName), ...
    fullfile(cfg.plotDir, sprintf('soc_eta_vs_iteration_%s.png', safeName)));
end

function save_segmented_grid(imageName, img, methodResults, outPath)
fig = figure('Visible', 'off', 'Position', [100 100 1600 700], ...
    'Color', 'w', 'InvertHardcopy', 'off');
imageSize = size(img);
totalPanels = numel(methodResults) + 1;
cols = ceil(totalPanels / 2);

subplot(2, cols, 1);
style_image_axes(gca);
image(img);
axis image off;
title('Original', 'Color', 'k', 'FontWeight', 'bold');

for i = 1:numel(methodResults)
    r = methodResults{i};
    segImg = reconstruct_segmented_image(r.labels, r.centers_rgb, imageSize);
    subplot(2, cols, i + 1);
    style_image_axes(gca);
    image(segImg);
    axis image off;
    title(strrep(r.method, '_', '\_'), 'Color', 'k', 'FontWeight', 'bold');
end

annotation(fig, 'textbox', [0 0.94 1 0.05], ...
    'String', sprintf('Segmentation comparison: %s', strrep(imageName, '_', '\_')), ...
    'HorizontalAlignment', 'center', 'EdgeColor', 'none', ...
    'FontWeight', 'bold', 'Color', 'k');
saveas(fig, outPath);
close(fig);
end

function plot_iteration_curve(iterations, values, yLabelText, plotTitle, outPath)
fig = figure('Visible', 'off', 'Color', 'w', 'InvertHardcopy', 'off');
plot(iterations, values, 'o-', 'LineWidth', 1.6, 'MarkerSize', 6);
grid on;
style_plot_axes(gca);
xlabel('Iteration', 'Color', 'k');
ylabel(yLabelText, 'Color', 'k');
title(plotTitle, 'Color', 'k', 'FontWeight', 'bold');
saveas(fig, outPath);
close(fig);
end

function plot_matrix_curve(iterations, values, yLabelText, plotTitle, outPath, seriesPrefix)
fig = figure('Visible', 'off', 'Color', 'w', 'InvertHardcopy', 'off');
plot(iterations, values, 'o-', 'LineWidth', 1.3, 'MarkerSize', 4);
grid on;
style_plot_axes(gca);
xlabel('Iteration', 'Color', 'k');
ylabel(yLabelText, 'Color', 'k');
title(plotTitle, 'Color', 'k', 'FontWeight', 'bold');

labels = cell(1, size(values, 2));
for i = 1:size(values, 2)
    labels{i} = sprintf('%s %d', seriesPrefix, i);
end
lgd = legend(labels, 'Location', 'best');
set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.25 0.25 0.25]);

saveas(fig, outPath);
close(fig);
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

function style_image_axes(ax)
set(ax, ...
    'Color', 'w', ...
    'XColor', 'k', ...
    'YColor', 'k');
end
