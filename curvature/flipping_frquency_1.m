clc
clear
close all

%% ============================================================
% RANDOM DATA - FLIP FREQUENCY ANALYSIS
%
% INPUT FILES:
%
% CurvatureTimeSeries_bck_001.mat
% CurvatureTimeSeries_bck_002.mat
% CurvatureTimeSeries_bck_003.mat
% ...
%
% The files must contain:
%
%       objClass
%       objCurvature
%
% OUTPUT:
%
%       FlipFrequency_RANDOM.mat
%
% Columns of FlipResults:
%
%   1 = CellNumber
%   2 = ObjectNumber
%   3 = ShapeFlipCount
%   4 = MeanHSignFlipCount
%
% ShapeFlipCount:
%   Number of changes in object shape class between
%   consecutive time points.
%
% MeanHSignFlipCount:
%   Number of changes in the SIGN of MeanH between
%   consecutive time points.
%% ============================================================


%% ============================================================
% FIND RANDOM FILES
%% ============================================================

files = dir('CurvatureTimeSeries_bck_*.mat');


%% ============================================================
% CHECK WHETHER FILES WERE FOUND
%% ============================================================

if isempty(files)

    error([ ...
        'No files matching ', ...
        'CurvatureTimeSeries_bck_*.mat were found.']);

end


fprintf('\n');
fprintf('====================================================\n');
fprintf('RANDOM DATA FLIP ANALYSIS\n');
fprintf('====================================================\n');

fprintf('\nFound %d random files.\n\n',length(files));


%% ============================================================
% EXTRACT CELL NUMBERS
%% ============================================================

nFiles = length(files);

CellNumber = nan(nFiles,1);


for f = 1:nFiles

    fname = files(f).name;


    %% --------------------------------------------------------
    % Extract number from:
    %
    % CurvatureTimeSeries_bck_001.mat
    %% --------------------------------------------------------

    token = regexp( ...
        fname, ...
        '^CurvatureTimeSeries_bck_(\d+)\.mat$', ...
        'tokens');


    if isempty(token)

        warning( ...
            'Filename does not match expected pattern: %s', ...
            fname);

        continue

    end


    CellNumber(f) = ...
        str2double(token{1}{1});

end


%% ============================================================
% REMOVE INVALID FILES
%% ============================================================

validFiles = ...
    ~isnan(CellNumber);


files = files(validFiles);

CellNumber = CellNumber(validFiles);


%% ============================================================
% SORT BY CELL NUMBER
%% ============================================================

[CellNumber,sortIdx] = ...
    sort(CellNumber);


files = files(sortIdx);


%% ============================================================
% DISPLAY FILE ORDER
%% ============================================================

fprintf('Files that will be analysed:\n\n');


for f = 1:length(files)

    fprintf( ...
        'Cell %03d  -->  %s\n', ...
        CellNumber(f), ...
        files(f).name);

end


fprintf('\nTotal valid files = %d\n',length(files));


%% ============================================================
% RESULT MATRIX
%
% Columns:
%
% 1 = CellNumber
% 2 = ObjectNumber
% 3 = ShapeFlipCount
% 4 = MeanHSignFlipCount
%% ============================================================

FlipResults = [];


%% ============================================================
% PROCESS EACH FILE
%% ============================================================

for f = 1:length(files)


    fprintf('\n');
    fprintf('----------------------------------------------------\n');
    fprintf( ...
        'Processing Cell %03d (%d/%d)\n', ...
        CellNumber(f), ...
        f, ...
        length(files));


    %% ========================================================
    % LOAD DATA
    %% ========================================================

    S = load( ...
        fullfile(files(f).folder,files(f).name), ...
        'objClass', ...
        'objCurvature');


    %% ========================================================
    % CHECK VARIABLES
    %% ========================================================

    if ~isfield(S,'objClass')

        warning( ...
            '%s does not contain objClass. Skipping.', ...
            files(f).name);

        continue

    end


    if ~isfield(S,'objCurvature')

        warning( ...
            '%s does not contain objCurvature. Skipping.', ...
            files(f).name);

        continue

    end


    objClass = S.objClass;

    objCurvature = S.objCurvature;


    %% ========================================================
    % NUMBER OF OBJECTS
    %% ========================================================

    nObjects = length(objClass);


    fprintf( ...
        'Number of objects = %d\n', ...
        nObjects);


    %% ========================================================
    % OBJECT LOOP
    %% ========================================================

    for obj = 1:nObjects


        %% ====================================================
        % GET SHAPE CLASS TIME SERIES
        %% ====================================================

        seq = objClass{obj};


        %% ----------------------------------------------------
        % Remove NaN values
        %% ----------------------------------------------------

        seq = ...
            seq(~isnan(seq));


        %% ----------------------------------------------------
        % Need at least two time points
        %% ----------------------------------------------------

        if length(seq) < 2

            ShapeFlipCount = NaN;

        else


            %% =================================================
            % COUNT SHAPE FLIPS
            %
            % Every change from one state to another is one
            % flip.
            %
            % Example:
            %
            % Peak
            % Peak
            % Saddle
            % Saddle
            % Valley
            % Peak
            %
            % flips:
            %
            % Peak -> Saddle = 1
            % Saddle -> Valley = 1
            % Valley -> Peak = 1
            %
            % Total = 3
            %% =================================================

            ShapeFlipCount = ...
                sum( ...
                    seq(2:end) ~= ...
                    seq(1:end-1));

        end


        %% ====================================================
        % GET MEAN CURVATURE TIME SERIES
        %% ====================================================

        curvatureMat = ...
            objCurvature{obj};


        %% ----------------------------------------------------
        % MeanH is column 2
        %% ----------------------------------------------------

        if size(curvatureMat,2) < 2

            MeanHSignFlipCount = NaN;

        else

            MeanH = ...
                curvatureMat(:,2);


            %% ------------------------------------------------
            % Remove NaN values
            %% ------------------------------------------------

            MeanH = ...
                MeanH(~isnan(MeanH));


            %% ------------------------------------------------
            % Need at least two values
            %% ------------------------------------------------

            if length(MeanH) < 2

                MeanHSignFlipCount = NaN;

            else


                %% =============================================
                % CONVERT TO SIGN
                %
                % MeanH < 0  --> -1
                % MeanH > 0  --> +1
                % MeanH = 0  -->  0
                %% =============================================

                signH = sign(MeanH);


                %% =============================================
                % HANDLE ZERO VALUES
                %
                % A zero is not considered a separate sign.
                %
                % Example:
                %
                % -  -  0  0  +  +
                %
                % becomes:
                %
                % -  -  -  -  +  +
                %
                % and therefore gives ONE sign flip.
                %% =============================================

                %% ------------------------------------------------
                % Find first non-zero value
                %% ------------------------------------------------

                firstNonZero = ...
                    find(signH ~= 0,1,'first');


                if isempty(firstNonZero)

                    % Entire sequence is zero

                    MeanHSignFlipCount = 0;


                else


                    %% =========================================
                    % If sequence begins with zero,
                    % assign it the first non-zero sign
                    %% =========================================

                    if firstNonZero > 1

                        signH(1:firstNonZero-1) = ...
                            signH(firstNonZero);

                    end


                    %% =========================================
                    % Propagate previous sign through zeros
                    %% =========================================

                    for k = firstNonZero+1:length(signH)

                        if signH(k) == 0

                            signH(k) = ...
                                signH(k-1);

                        end

                    end


                    %% =========================================
                    % COUNT SIGN CHANGES
                    %% =========================================

                    MeanHSignFlipCount = ...
                        sum( ...
                            signH(2:end) ~= ...
                            signH(1:end-1));

                end

            end

        end


        %% ====================================================
        % ADD THIS OBJECT TO RESULT MATRIX
        %% ====================================================

        FlipResults = [ ...
            FlipResults; ...
            CellNumber(f), ...
            obj, ...
            ShapeFlipCount, ...
            MeanHSignFlipCount];


        %% ====================================================
        % PRINT RESULT
        %% ====================================================

        fprintf( ...
            'Object %d: Shape flips = %g, MeanH sign flips = %g\n', ...
            obj, ...
            ShapeFlipCount, ...
            MeanHSignFlipCount);


    end

end


%% ============================================================
% COLUMN NAMES
%% ============================================================

FlipResultsColumnNames = { ...
    'CellNumber', ...
    'ObjectNumber', ...
    'ShapeFlipCount', ...
    'MeanHSignFlipCount'};


%% ============================================================
% DISPLAY FINAL MATRIX
%% ============================================================

fprintf('\n');
fprintf('====================================================\n');
fprintf('FINAL RANDOM FLIP MATRIX\n');
fprintf('====================================================\n');

disp(FlipResults);


%% ============================================================
% BASIC SUMMARY
%% ============================================================

ShapeFlipData = ...
    FlipResults(:,3);


MeanHFlipData = ...
    FlipResults(:,4);


ShapeFlipData = ...
    ShapeFlipData(~isnan(ShapeFlipData));


MeanHFlipData = ...
    MeanHFlipData(~isnan(MeanHFlipData));


fprintf('\n');
fprintf('====================================================\n');
fprintf('SUMMARY\n');
fprintf('====================================================\n');


fprintf('\nShape flips:\n');

fprintf( ...
    'Number of objects = %d\n', ...
    length(ShapeFlipData));

fprintf( ...
    'Mean   = %.3f\n', ...
    mean(ShapeFlipData));

fprintf( ...
    'Median = %.3f\n', ...
    median(ShapeFlipData));

fprintf( ...
    'Min    = %.3f\n', ...
    min(ShapeFlipData));

fprintf( ...
    'Max    = %.3f\n', ...
    max(ShapeFlipData));


fprintf('\nMeanH sign flips:\n');

fprintf( ...
    'Number of objects = %d\n', ...
    length(MeanHFlipData));

fprintf( ...
    'Mean   = %.3f\n', ...
    mean(MeanHFlipData));

fprintf( ...
    'Median = %.3f\n', ...
    median(MeanHFlipData));

fprintf( ...
    'Min    = %.3f\n', ...
    min(MeanHFlipData));

fprintf( ...
    'Max    = %.3f\n', ...
    max(MeanHFlipData));


%% ============================================================
% SAVE RANDOM RESULT
%% ============================================================

analysisName = 'RANDOM';


save( ...
    'FlipFrequency_RANDOM.mat', ...
    'FlipResults', ...
    'FlipResultsColumnNames', ...
    'analysisName');


%% ============================================================
% CONFIRM
%% ============================================================

fprintf('\n');
fprintf('====================================================\n');
fprintf('DONE\n');
fprintf('====================================================\n');

fprintf('\nSaved file:\n');

fprintf('FlipFrequency_RANDOM.mat\n');

fprintf('\nMatrix dimensions:\n');

fprintf( ...
    '%d objects x %d variables\n', ...
    size(FlipResults,1), ...
    size(FlipResults,2));

fprintf('\nColumn order:\n');

fprintf('1 = CellNumber\n');
fprintf('2 = ObjectNumber\n');
fprintf('3 = ShapeFlipCount\n');
fprintf('4 = MeanHSignFlipCount\n');

fprintf('\n');