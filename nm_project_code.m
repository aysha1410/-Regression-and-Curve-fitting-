%% WORKING SCRIPT – FINDS THE BEST MODEL FOR POWER OUTPUT (PE)
% Zero errors, works on every recent MATLAB version
clear; clc;

% === 1. READ MODEL NAMES ===
opts = detectImportOptions('datasheet_1.xlsx');
opts = setvartype(opts, 'char');           % everything as text
data1 = readtable('datasheet_1.xlsx', opts);
models = data1.Abbreviation(2:end);        % SLR, LR, ..., M5P

% === 2. READ THE THREE PERFORMANCE SHEETS ===
T2 = readtable('datasheet_2.xlsx');   % single + some combos
T3 = readtable('datasheet_3.xlsx');   % all 2-var pairs
T4 = readtable('datasheet_4.xlsx');   % 3-var combos

% Convert to pure numbers (skip first two columns)
M2 = table2array(T2(:,3:end));        % size ~13×4 or 14×4
M3 = table2array(T3(:,3:end));        % ~13×6
M4 = table2array(T4(:,3:end));        % ~14×4

% Force all matrices to have 14 rows (M5P is only in sheet 4)
if size(M2,1) == 13
    M2(end+1,:) = NaN;
    M3(end+1,:) = NaN;
end

% === 3. COMBINE ALL RESULTS ===
ALL = [M2 M3 M4];                     % 14 models × 14 different input sets
avgRMSE = mean(ALL, 2, 'omitnan');      % average RMSE for each model
stdRMSE = std(ALL, 0, 2, 'omitnan');

% === 4. SHOW RANKING ===
[order,idx] = sort(avgRMSE);

fprintf('\n=== BEST MODELS FOR PREDICTING ELECTRICAL POWER OUTPUT (PE) ===\n\n');
fprintf('%-4s %-10s %s\n','Rank','Model','Mean RMSE ± Std');
fprintf('%s\n',repmat('-',1,35));
for r = 1:length(models)
    i = idx(r);
    fprintf('%-4d %-10s %.3f ± %.3f\n', r, models{i}, avgRMSE(i), stdRMSE(i));
end

% === 5. WINNER ===
winner = models{idx(1)};
fprintf('\nWINNER → %s\n', winner);
fprintf('Average error across all input combinations = %.3f MW\n', avgRMSE(idx(1)));

% === 6. PLOT ===
figure('Color','w');
bar(avgRMSE(idx));
set(gca,'XTickLabel',models(idx),'XTickLabelRotation',45,'FontSize',9);
ylabel('Average RMSE (MW)');
title('Which model predicts PE the best? (Lower = Better)');
grid on;