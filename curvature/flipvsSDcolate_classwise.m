clc;
clear;
close all;


%% ============================================================
% COMBINE TWO CLASS-WISE FLIP DATASETS
%
% Each input MAT file should contain:
%
%   All_CellID
%   All_ObjectID
%   All_DeltaSD
%   All_PeakFlipCount
%   All_SaddleFlipCount
%   All_ValleyFlipCount
%
% The two datasets are concatenated object-wise.
%
% Then:
%
%   PeakFlipCount   vs DeltaSD
%   SaddleFlipCount vs DeltaSD
%   ValleyFlipCount vs DeltaSD
%
% are calculated using the combined data.
%% ============================================================



%% ============================================================
% SELECT FIRST MAT FILE
%% ============================================================

[file1,path1] = uigetfile( ...
    '*.mat', ...
    'Select FIRST class-wise flip MAT file');

if isequal(file1,0)
    error('First MAT file was not selected.');
end


%% ============================================================
% SELECT SECOND MAT FILE
%% ============================================================

[file2,path2] = uigetfile( ...
    '*.mat', ...
    'Select SECOND class-wise flip MAT file');

if isequal(file2,0)
    error('Second MAT file was not selected.');
end



%% ============================================================
% LOAD DATA
%% ============================================================

D1 = load( ...
    fullfile(path1,file1), ...
    'All_CellID', ...
    'All_ObjectID', ...
    'All_DeltaSD', ...
    'All_PeakFlipCount', ...
    'All_SaddleFlipCount', ...
    'All_ValleyFlipCount');


D2 = load( ...
    fullfile(path2,file2), ...
    'All_CellID', ...
    'All_ObjectID', ...
    'All_DeltaSD', ...
    'All_PeakFlipCount', ...
    'All_SaddleFlipCount', ...
    'All_ValleyFlipCount');



%% ============================================================
% CHECK REQUIRED VARIABLES
%% ============================================================

requiredVars = { ...
    'All_CellID', ...
    'All_ObjectID', ...
    'All_DeltaSD', ...
    'All_PeakFlipCount', ...
    'All_SaddleFlipCount', ...
    'All_ValleyFlipCount'};


for i = 1:length(requiredVars)

    if ~isfield(D1,requiredVars{i})

        error( ...
            'First file does not contain %s.', ...
            requiredVars{i});

    end


    if ~isfield(D2,requiredVars{i})

        error( ...
            'Second file does not contain %s.', ...
            requiredVars{i});

    end

end



%% ============================================================
% DISPLAY INPUT INFORMATION
%% ============================================================

fprintf('\n');
fprintf('====================================================\n');
fprintf('INPUT DATASETS\n');
fprintf('====================================================\n');

fprintf('\nFirst dataset:\n');
fprintf('%s\n',file1);
fprintf('Objects = %d\n',length(D1.All_DeltaSD));

fprintf('\nSecond dataset:\n');
fprintf('%s\n',file2);
fprintf('Objects = %d\n',length(D2.All_DeltaSD));



%% ============================================================
% COMBINE DATA
%
% IMPORTANT:
% OBJECTS ARE CONCATENATED.
%
% NO AVERAGING IS PERFORMED.
%% ============================================================

All_CellID = [ ...
    D1.All_CellID(:); ...
    D2.All_CellID(:)];


All_ObjectID = [ ...
    D1.All_ObjectID(:); ...
    D2.All_ObjectID(:)];


All_DeltaSD = [ ...
    D1.All_DeltaSD(:); ...
    D2.All_DeltaSD(:)];


All_PeakFlipCount = [ ...
    D1.All_PeakFlipCount(:); ...
    D2.All_PeakFlipCount(:)];


All_SaddleFlipCount = [ ...
    D1.All_SaddleFlipCount(:); ...
    D2.All_SaddleFlipCount(:)];


All_ValleyFlipCount = [ ...
    D1.All_ValleyFlipCount(:); ...
    D2.All_ValleyFlipCount(:)];



%% ============================================================
% DATASET ID
%
% Useful for keeping track of which object came from
% which dataset.
%% ============================================================

All_DatasetID = [ ...
    ones(length(D1.All_DeltaSD),1); ...
    2*ones(length(D2.All_DeltaSD),1)];



%% ============================================================
% TOTAL NUMBER OF OBJECTS
%% ============================================================

fprintf('\n');
fprintf('Combined objects = %d\n',length(All_DeltaSD));



%% ============================================================
% PEAK
%% ============================================================

validPeak = ...
    ~isnan(All_DeltaSD) & ...
    ~isnan(All_PeakFlipCount);


xPeak = ...
    All_DeltaSD(validPeak);


yPeak = ...
    All_PeakFlipCount(validPeak);


if length(xPeak) < 3

    error('Not enough valid data for Peak correlation.');

end


[PeakFlipCorr,PeakFlipP] = ...
    corr( ...
    xPeak, ...
    yPeak, ...
    'Type','Spearman');



%% ============================================================
% SADDLE
%% ============================================================

validSaddle = ...
    ~isnan(All_DeltaSD) & ...
    ~isnan(All_SaddleFlipCount);


xSaddle = ...
    All_DeltaSD(validSaddle);


ySaddle = ...
    All_SaddleFlipCount(validSaddle);


if length(xSaddle) < 3

    error('Not enough valid data for Saddle correlation.');

end


[SaddleFlipCorr,SaddleFlipP] = ...
    corr( ...
    xSaddle, ...
    ySaddle, ...
    'Type','Spearman');



%% ============================================================
% VALLEY
%% ============================================================

validValley = ...
    ~isnan(All_DeltaSD) & ...
    ~isnan(All_ValleyFlipCount);


xValley = ...
    All_DeltaSD(validValley);


yValley = ...
    All_ValleyFlipCount(validValley);


if length(xValley) < 3

    error('Not enough valid data for Valley correlation.');

end


[ValleyFlipCorr,ValleyFlipP] = ...
    corr( ...
    xValley, ...
    yValley, ...
    'Type','Spearman');



%% ============================================================
% DISPLAY RESULTS
%% ============================================================

fprintf('\n');
fprintf('====================================================\n');
fprintf('COMBINED DATASET CORRELATIONS\n');
fprintf('====================================================\n');

fprintf('\n');

fprintf('PEAK FLIPS vs DeltaSD\n');
fprintf('N = %d\n',length(xPeak));
fprintf('Spearman r = %.4f\n',PeakFlipCorr);
fprintf('p value     = %.6g\n',PeakFlipP);


fprintf('\n');

fprintf('SADDLE FLIPS vs DeltaSD\n');
fprintf('N = %d\n',length(xSaddle));
fprintf('Spearman r = %.4f\n',SaddleFlipCorr);
fprintf('p value     = %.6g\n',SaddleFlipP);


fprintf('\n');

fprintf('VALLEY FLIPS vs DeltaSD\n');
fprintf('N = %d\n',length(xValley));
fprintf('Spearman r = %.4f\n',ValleyFlipCorr);
fprintf('p value     = %.6g\n',ValleyFlipP);



%% ============================================================
% PLOT 1
%
% PEAK
%% ============================================================

figure( ...
    'Color','w', ...
    'Position',[100 100 700 600]);


scatter( ...
    xPeak, ...
    yPeak, ...
    45, ...
    'k', ...
    'filled', ...
    'MarkerFaceAlpha',0.5);


hold on;


%% ------------------------------------------------------------
% LINEAR FIT FOR VISUALIZATION ONLY
%% ------------------------------------------------------------

if length(xPeak) >= 2

    fitCoeff = ...
        polyfit(xPeak,yPeak,1);


    xFit = ...
        linspace( ...
        min(xPeak), ...
        max(xPeak), ...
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

ylabel('Peak \rightarrow non-Peak transitions');


title( ...
    sprintf( ...
    'Peak flips vs \\DeltaSD\nSpearman r = %.2f, p = %.3g', ...
    PeakFlipCorr, ...
    PeakFlipP));


grid on;


saveas( ...
    gcf, ...
    'Combined_PeakFlip_vs_DeltaSD.png');



%% ============================================================
% PLOT 2
%
% SADDLE
%% ============================================================

figure( ...
    'Color','w', ...
    'Position',[850 100 700 600]);


scatter( ...
    xSaddle, ...
    ySaddle, ...
    45, ...
    'k', ...
    'filled', ...
    'MarkerFaceAlpha',0.5);


hold on;


%% ------------------------------------------------------------
% LINEAR FIT FOR VISUALIZATION ONLY
%% ------------------------------------------------------------

if length(xSaddle) >= 2

    fitCoeff = ...
        polyfit(xSaddle,ySaddle,1);


    xFit = ...
        linspace( ...
        min(xSaddle), ...
        max(xSaddle), ...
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

ylabel('Saddle \rightarrow non-Saddle transitions');


title( ...
    sprintf( ...
    'Saddle flips vs \\DeltaSD\nSpearman r = %.2f, p = %.3g', ...
    SaddleFlipCorr, ...
    SaddleFlipP));


grid on;


saveas( ...
    gcf, ...
    'Combined_SaddleFlip_vs_DeltaSD.png');



%% ============================================================
% PLOT 3
%
% VALLEY
%% ============================================================

figure( ...
    'Color','w', ...
    'Position',[400 500 700 600]);


scatter( ...
    xValley, ...
    yValley, ...
    45, ...
    'k', ...
    'filled', ...
    'MarkerFaceAlpha',0.5);


hold on;


%% ------------------------------------------------------------
% LINEAR FIT FOR VISUALIZATION ONLY
%% ------------------------------------------------------------

if length(xValley) >= 2

    fitCoeff = ...
        polyfit(xValley,yValley,1);


    xFit = ...
        linspace( ...
        min(xValley), ...
        max(xValley), ...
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

ylabel('Valley \rightarrow non-Valley transitions');


title( ...
    sprintf( ...
    'Valley flips vs \\DeltaSD\nSpearman r = %.2f, p = %.3g', ...
    ValleyFlipCorr, ...
    ValleyFlipP));


grid on;


saveas( ...
    gcf, ...
    'Combined_ValleyFlip_vs_DeltaSD.png');



%% ============================================================
% SAVE COMBINED DATA
%% ============================================================

save( ...
    'COMBINED_classwise_flip_vs_deltaSD.mat', ...
    'All_CellID', ...
    'All_ObjectID', ...
    'All_DatasetID', ...
    'All_DeltaSD', ...
    'All_PeakFlipCount', ...
    'All_SaddleFlipCount', ...
    'All_ValleyFlipCount', ...
    'PeakFlipCorr', ...
    'PeakFlipP', ...
    'SaddleFlipCorr', ...
    'SaddleFlipP', ...
    'ValleyFlipCorr', ...
    'ValleyFlipP');



%% ============================================================
% FINAL MESSAGE
%% ============================================================

fprintf('\n');
fprintf('====================================================\n');
fprintf('COMBINATION COMPLETE\n');
fprintf('====================================================\n');

fprintf('\n');
fprintf('Dataset 1 objects = %d\n',length(D1.All_DeltaSD));
fprintf('Dataset 2 objects = %d\n',length(D2.All_DeltaSD));
fprintf('Combined objects  = %d\n',length(All_DeltaSD));

fprintf('\n');

fprintf('Peak:   r = %.4f, p = %.6g\n', ...
    PeakFlipCorr,PeakFlipP);

fprintf('Saddle: r = %.4f, p = %.6g\n', ...
    SaddleFlipCorr,SaddleFlipP);

fprintf('Valley: r = %.4f, p = %.6g\n', ...
    ValleyFlipCorr,ValleyFlipP);

fprintf('\n');

fprintf('Saved:\n');
fprintf('COMBINED_classwise_flip_vs_deltaSD.mat\n');
fprintf('Combined_PeakFlip_vs_DeltaSD.png\n');
fprintf('Combined_SaddleFlip_vs_DeltaSD.png\n');
fprintf('Combined_ValleyFlip_vs_DeltaSD.png\n');