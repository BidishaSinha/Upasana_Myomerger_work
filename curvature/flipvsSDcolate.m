clc;
clear;
close all;


%% ============================================================
% COLLATE ALL FLIP .MAT FILES
%
% Each input .mat file should contain:
%
%   All_CellID
%   All_ObjectID
%   All_DeltaSD
%   All_ShapeFlipCount
%   All_MeanHSignFlipCount
%
% The code combines all files and calculates:
%
%   1. Shape flip number vs DeltaSD
%   2. MeanH sign-flip number vs DeltaSD
%
% using Spearman correlation.
%% ============================================================



%% ============================================================
% SELECT MAT FILES
%% ============================================================

[matFiles,matPath] = uigetfile( ...
    '*.mat', ...
    'Select all flip .mat files', ...
    'MultiSelect','on');


if isequal(matFiles,0)

    error('No .mat files selected.');

end


if ischar(matFiles)

    matFiles = {matFiles};

end



fprintf('\n');
fprintf('====================================================\n');
fprintf('FILES SELECTED\n');
fprintf('====================================================\n');


for i = 1:length(matFiles)

    fprintf('%d. %s\n', ...
        i, ...
        matFiles{i});

end



%% ============================================================
% INITIALIZE GLOBAL STORAGE
%% ============================================================

All_CellID = [];

All_ObjectID = [];

All_DeltaSD = [];

All_ShapeFlipCount = [];

All_MeanHSignFlipCount = [];



%% ============================================================
% READ EACH MAT FILE
%% ============================================================

for i = 1:length(matFiles)


    fprintf('\n');
    fprintf('----------------------------------------------------\n');
    fprintf('Reading: %s\n',matFiles{i});
    fprintf('----------------------------------------------------\n');


    filePath = ...
        fullfile( ...
        matPath, ...
        matFiles{i});


    S = load(filePath);



    %% ========================================================
    % CHECK REQUIRED VARIABLES
    %% ========================================================

    requiredVariables = { ...
        'All_CellID', ...
        'All_ObjectID', ...
        'All_DeltaSD', ...
        'All_ShapeFlipCount', ...
        'All_MeanHSignFlipCount'};


    for v = 1:length(requiredVariables)

        if ~isfield(S,requiredVariables{v})

            error( ...
                ['File %s does not contain required variable ', ...
                 '%s'], ...
                matFiles{i}, ...
                requiredVariables{v});

        end

    end



    %% ========================================================
    % APPEND DATA
    %% ========================================================

    All_CellID = ...
        [All_CellID; S.All_CellID(:)];


    All_ObjectID = ...
        [All_ObjectID; S.All_ObjectID(:)];


    All_DeltaSD = ...
        [All_DeltaSD; S.All_DeltaSD(:)];


    All_ShapeFlipCount = ...
        [All_ShapeFlipCount; ...
         S.All_ShapeFlipCount(:)];


    All_MeanHSignFlipCount = ...
        [All_MeanHSignFlipCount; ...
         S.All_MeanHSignFlipCount(:)];



    fprintf( ...
        'Objects added: %d\n', ...
        length(S.All_DeltaSD));

end



%% ============================================================
% TOTAL OBJECTS
%% ============================================================

fprintf('\n');
fprintf('====================================================\n');
fprintf('TOTAL COLLATED DATA\n');
fprintf('====================================================\n');


fprintf( ...
    'Total objects = %d\n', ...
    length(All_DeltaSD));



%% ============================================================
% SHAPE FLIPS vs DELTASD
%% ============================================================

validShape = ...
    ~isnan(All_DeltaSD) & ...
    ~isnan(All_ShapeFlipCount);


if sum(validShape) < 3

    error( ...
        'Not enough valid objects for Shape Flip correlation.');

end


[FinalShapeFlipCorr,FinalShapeFlipP] = ...
    corr( ...
    All_DeltaSD(validShape), ...
    All_ShapeFlipCount(validShape), ...
    'Type','Spearman');



%% ============================================================
% MEAN H SIGN FLIPS vs DELTASD
%% ============================================================

validMeanH = ...
    ~isnan(All_DeltaSD) & ...
    ~isnan(All_MeanHSignFlipCount);


if sum(validMeanH) < 3

    error( ...
        'Not enough valid objects for MeanH correlation.');

end


[FinalMeanHFlipCorr,FinalMeanHFlipP] = ...
    corr( ...
    All_DeltaSD(validMeanH), ...
    All_MeanHSignFlipCount(validMeanH), ...
    'Type','Spearman');



%% ============================================================
% DISPLAY FINAL RESULTS
%% ============================================================

fprintf('\n');
fprintf('====================================================\n');
fprintf('FINAL COLLATED CORRELATIONS\n');
fprintf('====================================================\n');


fprintf('\n');


fprintf('SHAPE FLIP NUMBER vs DELTASD\n');

fprintf( ...
    'Spearman r = %.4f\n', ...
    FinalShapeFlipCorr);

fprintf( ...
    'p value     = %.6g\n', ...
    FinalShapeFlipP);


fprintf('\n');


fprintf('MEAN H SIGN-FLIP NUMBER vs DELTASD\n');

fprintf( ...
    'Spearman r = %.4f\n', ...
    FinalMeanHFlipCorr);

fprintf( ...
    'p value     = %.6g\n', ...
    FinalMeanHFlipP);



%% ============================================================
% SAVE COMBINED DATA
%% ============================================================

save( ...
    'FINAL_collated_flip_correlation.mat', ...
    'All_CellID', ...
    'All_ObjectID', ...
    'All_DeltaSD', ...
    'All_ShapeFlipCount', ...
    'All_MeanHSignFlipCount', ...
    'FinalShapeFlipCorr', ...
    'FinalShapeFlipP', ...
    'FinalMeanHFlipCorr', ...
    'FinalMeanHFlipP');



%% ============================================================
% FIGURE 1
%
% SHAPE FLIPS vs DELTASD
%% ============================================================

figure( ...
    'Color','w', ...
    'Position',[100 150 750 650]);


scatter( ...
    All_DeltaSD(validShape), ...
    All_ShapeFlipCount(validShape), ...
    45, ...
    'k', ...
    'filled', ...
    'MarkerFaceAlpha',0.5);


hold on



%% ============================================================
% FIT LINE
%
% ONLY VISUALIZATION
%
% STATISTICS = SPEARMAN
%% ============================================================

x = ...
    All_DeltaSD(validShape);


y = ...
    All_ShapeFlipCount(validShape);


if length(x) >= 2

    fitCoeff = ...
        polyfit(x,y,1);


    xFit = ...
        linspace( ...
        min(x), ...
        max(x), ...
        100);


    yFit = ...
        polyval(fitCoeff,xFit);


    plot( ...
        xFit, ...
        yFit, ...
        'k-', ...
        'LineWidth',1.5);

end



xlabel('\DeltaSD');

ylabel('Number of shape flips');


title( ...
    sprintf( ...
    'Shape flips vs \\DeltaSD\nSpearman r = %.3f, p = %.3g', ...
    FinalShapeFlipCorr, ...
    FinalShapeFlipP));


grid on



%% ============================================================
% SAVE FIGURE
%% ============================================================

saveas( ...
    gcf, ...
    'FINAL_ShapeFlip_vs_DeltaSD.png');



%% ============================================================
% FIGURE 2
%
% MEAN H SIGN FLIPS vs DELTASD
%% ============================================================

figure( ...
    'Color','w', ...
    'Position',[900 150 750 650]);


scatter( ...
    All_DeltaSD(validMeanH), ...
    All_MeanHSignFlipCount(validMeanH), ...
    45, ...
    'k', ...
    'filled', ...
    'MarkerFaceAlpha',0.5);


hold on



%% ============================================================
% FIT LINE
%% ============================================================

x = ...
    All_DeltaSD(validMeanH);


y = ...
    All_MeanHSignFlipCount(validMeanH);


if length(x) >= 2

    fitCoeff = ...
        polyfit(x,y,1);


    xFit = ...
        linspace( ...
        min(x), ...
        max(x), ...
        100);


    yFit = ...
        polyval(fitCoeff,xFit);


    plot( ...
        xFit, ...
        yFit, ...
        'k-', ...
        'LineWidth',1.5);

end



xlabel('\DeltaSD');

ylabel('Number of MeanH sign flips');


title( ...
    sprintf( ...
    'MeanH sign flips vs \\DeltaSD\nSpearman r = %.3f, p = %.3g', ...
    FinalMeanHFlipCorr, ...
    FinalMeanHFlipP));


grid on



%% ============================================================
% SAVE FIGURE
%% ============================================================

saveas( ...
    gcf, ...
    'FINAL_MeanHFlip_vs_DeltaSD.png');



%% ============================================================
% CREATE SUMMARY TABLE
%% ============================================================

AnalysisType = { ...
    'Shape flip number vs DeltaSD'; ...
    'MeanH sign-flip number vs DeltaSD'};


Spearman_r = [ ...
    FinalShapeFlipCorr; ...
    FinalMeanHFlipCorr];


P_value = [ ...
    FinalShapeFlipP; ...
    FinalMeanHFlipP];


N_objects = [ ...
    sum(validShape); ...
    sum(validMeanH)];


SummaryTable = table( ...
    AnalysisType, ...
    Spearman_r, ...
    P_value, ...
    N_objects);



%% ============================================================
% DISPLAY SUMMARY TABLE
%% ============================================================

fprintf('\n');
fprintf('====================================================\n');
fprintf('SUMMARY\n');
fprintf('====================================================\n');


disp(SummaryTable);



%% ============================================================
% SAVE SUMMARY TABLE
%% ============================================================

save( ...
    'FINAL_collated_flip_correlation.mat', ...
    'SummaryTable', ...
    '-append');



%% ============================================================
% FINAL MESSAGE
%% ============================================================

fprintf('\n');
fprintf('====================================================\n');
fprintf('DONE\n');
fprintf('====================================================\n');


fprintf('\n');

fprintf( ...
    'Final Shape Flip correlation: r = %.4f, p = %.6g\n', ...
    FinalShapeFlipCorr, ...
    FinalShapeFlipP);


fprintf( ...
    'Final MeanH Sign Flip correlation: r = %.4f, p = %.6g\n', ...
    FinalMeanHFlipCorr, ...
    FinalMeanHFlipP);


fprintf('\n');

fprintf( ...
    'Saved: FINAL_collated_flip_correlation.mat\n');

fprintf( ...
    'Saved: FINAL_ShapeFlip_vs_DeltaSD.png\n');

fprintf( ...
    'Saved: FINAL_MeanHFlip_vs_DeltaSD.png\n');