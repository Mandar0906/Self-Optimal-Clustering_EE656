function save_results_table(T, outPath)
% Writes table output to CSV, creating parent folder.

outDir = fileparts(outPath);
ensure_dir(outDir);
writetable(T, outPath);
fprintf('Saved table: %s\n', outPath);
end
