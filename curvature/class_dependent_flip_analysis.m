clc;
clear;
close all;


%% ============================================================
% CLASS-DEPENDENT FLIP ANALYSIS
%
% USE THIS CODE TWICE:
%
% First:
%       enter REAL
%
% Second:
%       enter RANDOM
%
%
% IMPORTANT:
% ONLY CurvatureTimeSeries*.mat files are used.
%
% NO radialSymmetry files are used.
%
%
% REAL filenames may include:
%
%   CurvatureTimeSeries_001.mat
%   CurvatureTimeSeries_002.mat
%   CurvatureTimeSeries_set2_001.mat
%   CurvatureTimeSeries_set2_002.mat
%
%
% RANDOM filenames may include:
%
%   CurvatureTimeSeries_bck_001.mat
%   CurvatureTimeSeries_bck_002.mat
%
%
% The code uses the LAST number in the filename as the cell ID.
%
%
% For every object:
%
% SHAPE FLIPS:
%
%   Peak    -> Saddle/Valley
%   Saddle  -> Peak/Valley
%   Valley  -> Peak/Saddle
%
%
% MEANH SIGN FLIPS:
%
%   sign(MeanH) changes from + to -
%   or
%   sign(MeanH) changes from - to +
%
% and the flip is assigned to the curvature class occupied
% immediately BEFORE the MeanH sign change.
%
%
% OUTPUT:
%
%   ClassDependentFlip_REAL.mat
%
% or
%
%   ClassDependentFlip_RANDOM.mat
%% ============================================================



%% ============================================================
% DATASET TYPE
%% ============================================================

datasetType = input( ...
    'Enter dataset type (REAL or RANDOM): ', ...
    's');


datasetType = upper(strtrim(datasetType));


if ~ismember(datasetType,{'REAL','RANDOM'})

    error('Please enter REAL or RANDOM.');

end



%% ============================================================
% SELECT CURVATURE FILES
%% ============================================================

[curvFiles,curvPath] = uigetfile( ...
    'CurvatureTimeSeries*.mat', ...
    ['Select ',datasetType,' CurvatureTimeSeries files'], ...
    'MultiSelect','on');


if isequal(curvFiles,0)

    error('No CurvatureTimeSeries files selected.');

end


if ischar(curvFiles)

    curvFiles = {curvFiles};

end



fprintf('\n');
fprintf('====================================================\n');
fprintf('%s DATA\n',datasetType);
fprintf('Files selected:\n');
fprintf('====================================================\n');


for i = 1:length(curvFiles)

    fprintf('%3d : %s\n', ...
        i, ...
        curvFiles{i});

end



%% ============================================================
% EXTRACT CELL NUMBER
%
% LAST number in filename is treated as cell number.
%
% Examples:
%
% CurvatureTimeSeries_001.mat
%                    -> 001
%
% CurvatureTimeSeries_set2_001.mat
%                              -> 001
%
% CurvatureTimeSeries_bck_001.mat
%                              -> 001
%% ============================================================

curvNum = zeros(length(curvFiles),1);


for i = 1:length(curvFiles)

    token = regexp( ...
        curvFiles{i}, ...
        '\d+', ...
        'match');


    if isempty(token)

        error( ...
            'Cannot identify cell number from %s', ...
            curvFiles{i});

    end


    curvNum(i) = ...
        str2double(token{end});

end



%% ============================================================
% CURVATURE CLASS DEFINITIONS
%
% SAME AS YOUR PREVIOUS CODE
%% ============================================================

Peak   = 1;
Saddle = 2;
Valley = 3;


StateNames = ...
    {'Peak','Saddle','Valley'};



%% ============================================================
% GLOBAL OBJECT STORAGE
%% ============================================================

All_CellID = [];

All_ObjectID = [];


%% ============================================================
% SHAPE FLIPS
%% ============================================================

All_PeakFlipCount = [];

All_SaddleFlipCount = [];

All_ValleyFlipCount = [];


%% ============================================================
% SHAPE FLIP OPPORTUNITIES
%
% Number of transitions starting from each class.
%
% Example:
%
% Peak -> Peak
%
% is an opportunity but NOT a flip.
%
% Peak -> Saddle
%
% is an opportunity AND a flip.
%% ============================================================

All_PeakOpportunities = [];

All_SaddleOpportunities = [];

All_ValleyOpportunities = [];


%% ============================================================
% MEANH SIGN FLIPS
%% ============================================================

All_PeakMeanHFlipCount = [];

All_SaddleMeanHFlipCount = [];

All_ValleyMeanHFlipCount = [];


%% ============================================================
% MEANH OPPORTUNITIES
%% ============================================================

All_PeakMeanHOpportunities = [];

All_SaddleMeanHOpportunities = [];

All_ValleyMeanHOpportunities = [];


%% ============================================================
% TOTAL FLIPS
%% ============================================================

All_TotalShapeFlips = [];

All_TotalMeanHFlips = [];



%% ============================================================
% OPTIONAL:
% STORE TRANSITION COUNTS BY CLASS
%
% This will allow us later to examine:
%
% Peak -> Saddle
% Peak -> Valley
% Saddle -> Peak
% Saddle -> Valley
% Valley -> Peak
% Valley -> Saddle
%% ============================================================

All_PeakToSaddle = [];

All_PeakToValley = [];

All_SaddleToPeak = [];

All_SaddleToValley = [];

All_ValleyToPeak = [];

All_ValleyToSaddle = [];



%% ============================================================
% PROCESS EACH CURVATURE FILE
%% ============================================================

for f = 1:length(curvFiles)


    fprintf('\n');
    fprintf('----------------------------------------------------\n');
    fprintf('Processing file %d/%d\n', ...
        f, ...
        length(curvFiles));
    fprintf('%s\n',curvFiles{f});
    fprintf('----------------------------------------------------\n');


    filePath = ...
        fullfile( ...
        curvPath, ...
        curvFiles{f});



    %% ========================================================
    % LOAD FILE
    %
    % We load the complete file first so that the code can
    % adapt if the MeanH variable is stored differently.
    %% ========================================================

    S = load(filePath);



    %% ========================================================
    % CHECK objClass
    %% ========================================================

    if ~isfield(S,'objClass')

        warning( ...
            'Skipping %s because objClass was not found.', ...
            curvFiles{f});

        continue;

    end



    %% ========================================================
    % CHECK FOR objCurvature
    %
    % Your previous code used objCurvature.
    %% ========================================================

    hasObjCurvature = ...
        isfield(S,'objCurvature');



    if hasObjCurvature

        fprintf('objCurvature found.\n');

    else

        fprintf( ...
            'objCurvature not found. MeanH analysis may be unavailable.\n');

    end



    %% ========================================================
    % NUMBER OF OBJECTS
    %% ========================================================

    nObj = length(S.objClass);


    fprintf( ...
        'Number of objects = %d\n', ...
        nObj);



    %% ========================================================
    % OBJECT LOOP
    %% ========================================================

    for obj = 1:nObj


        %% ====================================================
        % GET OBJECT CLASS SEQUENCE
        %% ====================================================

        seq = S.objClass{obj};


        if isempty(seq)

            continue;

        end


        seq = seq(:);


        %% ====================================================
        % REMOVE NaNs
        %% ====================================================

        seq = ...
            seq(~isnan(seq));


        if length(seq) < 2

            continue;

        end



        %% ====================================================
        % KEEP ONLY VALID CLASS VALUES
        %
        % 1 = Peak
        % 2 = Saddle
        % 3 = Valley
        %% ====================================================

        validClass = ...
            ismember(seq,[Peak Saddle Valley]);


        seq = seq(validClass);


        if length(seq) < 2

            continue;

        end



        %% ====================================================
        % FROM / TO
        %% ====================================================

        from = seq(1:end-1);

        to   = seq(2:end);



        %% ====================================================
        % OPPORTUNITIES
        %% ====================================================

        PeakOpportunities = ...
            sum(from == Peak);


        SaddleOpportunities = ...
            sum(from == Saddle);


        ValleyOpportunities = ...
            sum(from == Valley);



        %% ====================================================
        % SHAPE FLIPS
        %% ====================================================

        PeakFlipCount = ...
            sum( ...
            from == Peak & ...
            to ~= Peak);


        SaddleFlipCount = ...
            sum( ...
            from == Saddle & ...
            to ~= Saddle);


        ValleyFlipCount = ...
            sum( ...
            from == Valley & ...
            to ~= Valley);



        %% ====================================================
        % SPECIFIC TRANSITIONS
        %% ====================================================

        PeakToSaddle = ...
            sum(from == Peak & to == Saddle);


        PeakToValley = ...
            sum(from == Peak & to == Valley);


        SaddleToPeak = ...
            sum(from == Saddle & to == Peak);


        SaddleToValley = ...
            sum(from == Saddle & to == Valley);


        ValleyToPeak = ...
            sum(from == Valley & to == Peak);


        ValleyToSaddle = ...
            sum(from == Valley & to == Saddle);



        %% ====================================================
        % TOTAL SHAPE FLIPS
        %% ====================================================

        TotalShapeFlips = ...
            PeakFlipCount + ...
            SaddleFlipCount + ...
            ValleyFlipCount;



        %% ====================================================
        % INITIALIZE MEANH VALUES
        %% ====================================================

        PeakMeanHFlipCount = NaN;

        SaddleMeanHFlipCount = NaN;

        ValleyMeanHFlipCount = NaN;


        PeakMeanHOpportunities = NaN;

        SaddleMeanHOpportunities = NaN;

        ValleyMeanHOpportunities = NaN;


        TotalMeanHFlips = NaN;



        %% ====================================================
        % MEANH ANALYSIS
        %% ====================================================

        if hasObjCurvature


            curvatureData = ...
                S.objCurvature{obj};



            %% =================================================
            % DETERMINE HOW MEANH IS STORED
            %
            % Your previous code indicates:
            %
            % curvatureData(:,2) = MeanH
            %
            % so that is used here.
            %% =================================================

            if size(curvatureData,2) >= 2


                MeanH = ...
                    curvatureData(:,2);


                MeanH = MeanH(:);



                %% =============================================
                % objClass and MeanH must correspond in time.
                %% =============================================

                n = min( ...
                    length(S.objClass{obj}), ...
                    length(MeanH));


                originalClass = ...
                    S.objClass{obj}(1:n);


                MeanH = ...
                    MeanH(1:n);



                %% =============================================
                % REMOVE NaN CLASS
                %% =============================================

                valid = ...
                    ~isnan(originalClass) & ...
                    ismember(originalClass,[1 2 3]) & ...
                    ~isnan(MeanH);


                originalClass = ...
                    originalClass(valid);


                MeanH = ...
                    MeanH(valid);



                if length(MeanH) >= 2


                    %% =========================================
                    % SIGN OF MEANH
                    %% =========================================

                    signH = sign(MeanH);



                    %% =========================================
                    % ZERO VALUES
                    %
                    % A zero does not have a positive or negative
                    % sign.
                    %
                    % We remove zero values by carrying the last
                    % non-zero sign forward.
                    %% =========================================

                    nonZero = ...
                        find(signH ~= 0);


                    if ~isempty(nonZero)


                        firstNZ = nonZero(1);


                        %% =====================================
                        % If the beginning is zero, use first
                        % non-zero sign.
                        %% =====================================

                        if firstNZ > 1

                            signH(1:firstNZ-1) = ...
                                signH(firstNZ);

                        end



                        %% =====================================
                        % Propagate zeros
                        %% =====================================

                        for k = firstNZ+1:length(signH)


                            if signH(k) == 0

                                signH(k) = ...
                                    signH(k-1);

                            end


                        end



                        %% =====================================
                        % SIGN TRANSITIONS
                        %% =====================================

                        signFrom = ...
                            signH(1:end-1);


                        signTo = ...
                            signH(2:end);


                        classAtTime = ...
                            originalClass(1:end-1);



                        %% =====================================
                        % VALID
                        %% =====================================

                        validSign = ...
                            signFrom ~= 0 & ...
                            signTo ~= 0;


                        signFrom = ...
                            signFrom(validSign);


                        signTo = ...
                            signTo(validSign);


                        classAtTime = ...
                            classAtTime(validSign);



                        %% =====================================
                        % OPPORTUNITIES
                        %% =====================================

                        PeakMeanHOpportunities = ...
                            sum(classAtTime == Peak);


                        SaddleMeanHOpportunities = ...
                            sum(classAtTime == Saddle);


                        ValleyMeanHOpportunities = ...
                            sum(classAtTime == Valley);



                        %% =====================================
                        % SIGN FLIPS
                        %% =====================================

                        PeakMeanHFlipCount = ...
                            sum( ...
                            classAtTime == Peak & ...
                            signFrom ~= signTo);


                        SaddleMeanHFlipCount = ...
                            sum( ...
                            classAtTime == Saddle & ...
                            signFrom ~= signTo);


                        ValleyMeanHFlipCount = ...
                            sum( ...
                            classAtTime == Valley & ...
                            signFrom ~= signTo);



                        %% =====================================
                        % TOTAL MEANH FLIPS
                        %% =====================================

                        TotalMeanHFlips = ...
                            PeakMeanHFlipCount + ...
                            SaddleMeanHFlipCount + ...
                            ValleyMeanHFlipCount;


                    end

                end

            end

        end



        %% ====================================================
        % STORE OBJECT
        %% ====================================================

        All_CellID(end+1,1) = ...
            curvNum(f);


        All_ObjectID(end+1,1) = ...
            obj;



        %% ====================================================
        % SHAPE FLIPS
        %% ====================================================

        All_PeakFlipCount(end+1,1) = ...
            PeakFlipCount;


        All_SaddleFlipCount(end+1,1) = ...
            SaddleFlipCount;


        All_ValleyFlipCount(end+1,1) = ...
            ValleyFlipCount;



        %% ====================================================
        % OPPORTUNITIES
        %% ====================================================

        All_PeakOpportunities(end+1,1) = ...
            PeakOpportunities;


        All_SaddleOpportunities(end+1,1) = ...
            SaddleOpportunities;


        All_ValleyOpportunities(end+1,1) = ...
            ValleyOpportunities;



        %% ====================================================
        % MEANH FLIPS
        %% ====================================================

        All_PeakMeanHFlipCount(end+1,1) = ...
            PeakMeanHFlipCount;


        All_SaddleMeanHFlipCount(end+1,1) = ...
            SaddleMeanHFlipCount;


        All_ValleyMeanHFlipCount(end+1,1) = ...
            ValleyMeanHFlipCount;



        %% ====================================================
        % MEANH OPPORTUNITIES
        %% ====================================================

        All_PeakMeanHOpportunities(end+1,1) = ...
            PeakMeanHOpportunities;


        All_SaddleMeanHOpportunities(end+1,1) = ...
            SaddleMeanHOpportunities;


        All_ValleyMeanHOpportunities(end+1,1) = ...
            ValleyMeanHOpportunities;



        %% ====================================================
        % TOTALS
        %% ====================================================

        All_TotalShapeFlips(end+1,1) = ...
            TotalShapeFlips;


        All_TotalMeanHFlips(end+1,1) = ...
            TotalMeanHFlips;



        %% ====================================================
        % SPECIFIC TRANSITIONS
        %% ====================================================

        All_PeakToSaddle(end+1,1) = ...
            PeakToSaddle;


        All_PeakToValley(end+1,1) = ...
            PeakToValley;


        All_SaddleToPeak(end+1,1) = ...
            SaddleToPeak;


        All_SaddleToValley(end+1,1) = ...
            SaddleToValley;


        All_ValleyToPeak(end+1,1) = ...
            ValleyToPeak;


        All_ValleyToSaddle(end+1,1) = ...
            ValleyToSaddle;


    end

end



%% ============================================================
% CALCULATE SHAPE FLIP RATE
%% ============================================================

PeakFlipRate = ...
    All_PeakFlipCount ./ ...
    All_PeakOpportunities;


SaddleFlipRate = ...
    All_SaddleFlipCount ./ ...
    All_SaddleOpportunities;


ValleyFlipRate = ...
    All_ValleyFlipCount ./ ...
    All_ValleyOpportunities;



%% ============================================================
% CALCULATE MEANH SIGN-FLIP RATE
%% ============================================================

PeakMeanHFlipRate = ...
    All_PeakMeanHFlipCount ./ ...
    All_PeakMeanHOpportunities;


SaddleMeanHFlipRate = ...
    All_SaddleMeanHFlipCount ./ ...
    All_SaddleMeanHOpportunities;


ValleyMeanHFlipRate = ...
    All_ValleyMeanHFlipCount ./ ...
    All_ValleyMeanHOpportunities;



%% ============================================================
% DISPLAY RESULTS
%% ============================================================

fprintf('\n');
fprintf('====================================================\n');
fprintf('%s RESULTS\n',datasetType);
fprintf('====================================================\n');


fprintf('\nSHAPE FLIPS\n');


fprintf('Peak   : flips = %d, opportunities = %d, rate = %.6f\n', ...
    sum(All_PeakFlipCount), ...
    sum(All_PeakOpportunities), ...
    sum(All_PeakFlipCount) / sum(All_PeakOpportunities));


fprintf('Saddle : flips = %d, opportunities = %d, rate = %.6f\n', ...
    sum(All_SaddleFlipCount), ...
    sum(All_SaddleOpportunities), ...
    sum(All_SaddleFlipCount) / sum(All_SaddleOpportunities));


fprintf('Valley : flips = %d, opportunities = %d, rate = %.6f\n', ...
    sum(All_ValleyFlipCount), ...
    sum(All_ValleyOpportunities), ...
    sum(All_ValleyFlipCount) / sum(All_ValleyOpportunities));



fprintf('\nMEANH SIGN FLIPS\n');


fprintf('Peak   : flips = %d\n', ...
    nansum(All_PeakMeanHFlipCount));


fprintf('Saddle : flips = %d\n', ...
    nansum(All_SaddleMeanHFlipCount));


fprintf('Valley : flips = %d\n', ...
    nansum(All_ValleyMeanHFlipCount));



%% ============================================================
% SAVE
%% ============================================================

outputFile = ...
    sprintf( ...
    'ClassDependentFlip_%s.mat', ...
    datasetType);


save( ...
    outputFile, ...
    'datasetType', ...
    'StateNames', ...
    'All_CellID', ...
    'All_ObjectID', ...
    'All_PeakFlipCount', ...
    'All_SaddleFlipCount', ...
    'All_ValleyFlipCount', ...
    'All_PeakOpportunities', ...
    'All_SaddleOpportunities', ...
    'All_ValleyOpportunities', ...
    'All_PeakMeanHFlipCount', ...
    'All_SaddleMeanHFlipCount', ...
    'All_ValleyMeanHFlipCount', ...
    'All_PeakMeanHOpportunities', ...
    'All_SaddleMeanHOpportunities', ...
    'All_ValleyMeanHOpportunities', ...
    'All_TotalShapeFlips', ...
    'All_TotalMeanHFlips', ...
    'All_PeakToSaddle', ...
    'All_PeakToValley', ...
    'All_SaddleToPeak', ...
    'All_SaddleToValley', ...
    'All_ValleyToPeak', ...
    'All_ValleyToSaddle', ...
    'PeakFlipRate', ...
    'SaddleFlipRate', ...
    'ValleyFlipRate', ...
    'PeakMeanHFlipRate', ...
    'SaddleMeanHFlipRate', ...
    'ValleyMeanHFlipRate');



fprintf('\n');
fprintf('====================================================\n');
fprintf('DONE\n');
fprintf('====================================================\n');

fprintf('\nSaved:\n%s\n',outputFile);