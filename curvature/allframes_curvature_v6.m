% clc;
% clear;
% close all;

%% ============================================================
% PATH
%% ============================================================

olddir = cd('J:\NIKON_MYOTUBE_upasana_IRM_c2c12\irm-tirf repeat 3\early\24hr\movie');

ncell = 7;

folderName = ['rep_4' num2str(ncell,'%03d')];

if ~exist(folderName,'dir')
    mkdir(folderName);
end

%% ============================================================
% FILE NAMES
%% ============================================================

nameImg  = [num2str(ncell,'%03d') '.tif'];
tirfName = ['tirf_' num2str(ncell,'%03d') '.tif'];

%% ============================================================
% LOAD FLUORESCENCE IMAGE
%% ============================================================

I = imread(nameImg);

%% ============================================================
% TIRF CONVERSION PARAMETERS
%% ============================================================

inmin=571.99567;
conv= 6.81029;

info = imfinfo(tirfName);

nFramesTotal = numel(info);

blockSize = 50;

nFrames = floor(nFramesTotal/blockSize);

fprintf('Total frames in stack : %d\n',nFramesTotal);
fprintf('Frames per average    : %d\n',blockSize);
fprintf('Number of averages    : %d\n',nFrames);

%% ============================================================
% OBJECT SEGMENTATION
%% ============================================================

Iblur = imgaussfilt(I,10);

BW = imbinarize(mat2gray(I-Iblur),0.08);

BW = imfill(BW,'holes');

BW = imerode(BW,strel('disk',1));

BW = imdilate(BW,strel('disk',1));

BW = bwareaopen(BW,6);

LL = bwlabel(BW);

figure;
imshow(label2rgb(LL));
title('Detected Objects');

%% ============================================================
% REGION PROPERTIES
%% ============================================================

stats_U = regionprops(LL,I,...
    'Area',...
    'Centroid',...
    'WeightedCentroid',...
    'MeanIntensity',...
    'Eccentricity',...
    'EquivDiameter');

nAll = numel(stats_U);

%% ============================================================
% DISPLAY OBJECT NUMBERS
%% ============================================================

figure;
imshow(label2rgb(LL));
hold on

C = cat(1,stats_U.Centroid);

for k = 1:size(C,1)

    text(C(k,1),C(k,2),num2str(k),...
        'Color','w',...
        'FontSize',10,...
        'FontWeight','bold');

end

title('Object Numbers');

%% ============================================================
% MANUAL OBJECT SELECTION
%% ============================================================

% Uncomment if manual selection is desired

title('Click objects and press ENTER')

[yc,xc] = ginput;

selIdx = false(nAll,1);

for k = 1:numel(xc)

    d = hypot(C(:,1)-xc(k),C(:,2)-yc(k));

    [~,idx] = min(d);

    selIdx(idx) = true;

end

stats_U = stats_U(selIdx);

nObj = numel(stats_U);

fprintf('Objects selected : %d\n',nObj);

%% ============================================================
% PATCH PARAMETERS
%% ============================================================

px = 65;

fitPatchSize = 5;
halfFit = floor(fitPatchSize/2);

bigSize = 15;                  % 31x31 patch
patchSizeBig = 31;

[Xfit,Yfit] = meshgrid(-halfFit:halfFit);

Xfit = Xfit*px;
Yfit = Yfit*px;

x = Xfit(:);
y = Yfit(:);

AfitBase = [ ...
    ones(size(x)) ...
    x.^2 ...
    x.*y ...
    y.^2 ...
    x ...
    y];

%% ============================================================
% OUTPUT STORAGE
%% ============================================================

objCurvature  = cell(nObj,1);
objClass      = cell(nObj,1);
objTransition = cell(nObj,1);

%% ============================================================
% OBJECT LOOP
%% ============================================================

for i = 1:nObj

    fprintf('\nProcessing object %d of %d\n',i,nObj);

    wc = stats_U(i).WeightedCentroid;

    cx = round(wc(1));
    cy = round(wc(2));

    if cx-bigSize < 1 || ...
       cy-bigSize < 1 || ...
       cx+bigSize > size(I,2) || ...
       cy+bigSize > size(I,1)

        continue
    end

    curvatureMat = nan(nFrames,6);
    %% ------------- % OBJECT CONSTANTS %% ------------------
    meanInt = stats_U(i).MeanIntensity; 
    eqDiam = stats_U(i).EquivDiameter; 
    ecc = stats_U(i).Eccentricity; 
       
    curvatureMat = nan(nFrames,9);
    % 1 = Peak
    % 2 = Saddle
    % 3 = Valley

    classVec = nan(nFrames,1);

    %% ========================================================
    % VIDEO
    %% ========================================================

    videoName = fullfile(folderName,...
        sprintf('Object_%02d.mp4',i));

    v = VideoWriter(videoName,'MPEG-4');

    v.FrameRate = 8;

    open(v);

    %% ========================================================
    % FRAME LOOP
    %% ========================================================

    for t = 1:nFrames



startFrame = (t-1)*blockSize + 1;
endFrame   = min(t*blockSize,nFramesTotal);

Zsum = [];

for ff = startFrame:endFrame

    A = double(imread(tirfName,ff));

    Zframe = (A-inmin)./conv;

    if isempty(Zsum)
        Zsum = zeros(size(Zframe));
    end

    Zsum = Zsum + Zframe;

end

Z = Zsum/(endFrame-startFrame+1);

frameNo = startFrame;
frameCenters = (0:nFrames-1)*blockSize + 1;
        %% ----------------------------------------------------
        % 5x5 FITTING PATCH
        %% ----------------------------------------------------

        Zpatch = Z(...
            cy-halfFit:cy+halfFit,...
            cx-halfFit:cx+halfFit);

        Zp = Zpatch - mean(Zpatch(:));

        z = Zp(:);

        %% ----------------------------------------------------
        % QUADRATIC FIT
        %% ----------------------------------------------------

        coeff = AfitBase\z;

        b = coeff(2);
        c = coeff(3);
        d = coeff(4);

        zfitVec = AfitBase*coeff;

        ZfitPatch = reshape(zfitVec,...
            fitPatchSize,...
            fitPatchSize);

        %% ----------------------------------------------------
        % CURVATURES
        %% ----------------------------------------------------

        Hmat = [2*b c;
                c 2*d];

        eigvals = eig(Hmat);

        k1 = eigvals(1);
        k2 = eigvals(2);

        GaussianK = det(Hmat);

        MeanH = trace(Hmat)/2;

        %% ----------------------------------------------------
        % R²
        %% ----------------------------------------------------

        SSres = sum((z-zfitVec).^2);

        SStot = sum((z-mean(z)).^2);

        R2 = 1 - SSres/SStot;

        curvatureMat(t,:) = ...
            [frameNo ...
             MeanH ...
             GaussianK ...
             k1 ...
             k2 ...
             R2...
             meanInt...
             eqDiam...
             ecc];

        %% ----------------------------------------------------
        % CLASSIFICATION
        

        tol = 1e-6;

        if (k1 < -tol) && (k2 < -tol)

            classVec(t) = 1;      % Peak
            className = 'Peak';

        elseif (k1 > tol) && (k2 > tol)

            classVec(t) = 3;      % Valley
            className = 'Valley';

        else

            classVec(t) = 2;      % Saddle
            className = 'Saddle';

        end

       

        Zbig = Z(...
            cy-bigSize:cy+bigSize,...
            cx-bigSize:cx+bigSize);

        Zbig = Zbig - mean(Zpatch(:));

        %% ----------------------------------------------------
        % COORDINATES
        %% ----------------------------------------------------

        [Xb,Yb] = meshgrid(-bigSize:bigSize);

        Xb = Xb*px;
        Yb = Yb*px;


        Zfit_big = nan(patchSizeBig);

        center = bigSize + 1;

        Zfit_big( ...
            center-halfFit:center+halfFit,...
            center-halfFit:center+halfFit) = ZfitPatch;

        %% ----------------------------------------------------
        % MOVIE FRAME
       

        figure(100);
        clf

        h1 = surf(Xb,Yb,Zbig);

        set(h1,...
            'EdgeColor','none',...
            'FaceAlpha',0.25);

        hold on

        h2 = mesh(Xb,Yb,Zfit_big);

        set(h2,...
            'EdgeColor','m',...
            'FaceColor','none',...
            'LineWidth',1.5);

        scatter3(...
            0,...
            0,...
            Zbig(bigSize+1,bigSize+1),...
            100,...
            'r',...
            'filled');

        colormap turbo
        colorbar

        view(45,30)

        axis tight
        grid on

        xlabel('X (nm)',...
            'FontSize',14,...
            'FontWeight','bold')

        ylabel('Y (nm)',...
            'FontSize',14,...
            'FontWeight','bold')

        zlabel('Height (nm)',...
            'FontSize',14,...
            'FontWeight','bold')

        set(gca,...
            'FontSize',12,...
            'LineWidth',1.2)

        title({
            ['Object ' num2str(i)]
            ['Frame ' num2str(frameNo)]
            ['Classification : ' className]
            ['R^2 = ' num2str(R2,3)]
            ['k1 = ' num2str(k1,3) ', k2 = ' num2str(k2,3)]
            ['K = ' num2str(GaussianK,3)]
            ['H = ' num2str(MeanH,3)]
            })

        drawnow

        writeVideo(v,getframe(gcf));

    end

    close(v);

    objCurvature{i} = curvatureMat;
    objClass{i}     = classVec;
%% ========================================================
% EARLY / LATE CLASSIFICATION + CONFIDENCE
%
% 1 = Peak
% 2 = Saddle
% 3 = Valley
% 4 = Not Fit
%% ========================================================

R2threshold = 0.7;
nStateFrames = 20;

earlyIdx = 1:min(nStateFrames,nFrames);
lateIdx  = max(1,nFrames-nStateFrames+1):nFrames;

stateNames = {'Peak','Saddle','Valley','Not Fit'};

%% ===================== EARLY =====================

earlyValidMask = curvatureMat(earlyIdx,6) > R2threshold;
earlyClassesAll = classVec(earlyIdx);

earlyGoodClasses = earlyClassesAll(earlyValidMask);

if isempty(earlyGoodClasses)

    earlyState = 4;
    earlyConfidence = 0;

else

    counts = [ ...
        sum(earlyGoodClasses == 1), ...
        sum(earlyGoodClasses == 2), ...
        sum(earlyGoodClasses == 3)];

    totalValid = sum(counts);

    [maxCount, earlyState] = max(counts);

    earlyConfidence = (maxCount / totalValid) * 100;

end

%% ===================== LATE ======================

lateValidMask = curvatureMat(lateIdx,6) > R2threshold;
lateClassesAll = classVec(lateIdx);

lateGoodClasses = lateClassesAll(lateValidMask);

if isempty(lateGoodClasses)

    lateState = 4;
    lateConfidence = 0;

else

    counts = [ ...
        sum(lateGoodClasses == 1), ...
        sum(lateGoodClasses == 2), ...
        sum(lateGoodClasses == 3)];

    totalValid = sum(counts);

    [maxCount, lateState] = max(counts);

    lateConfidence = (maxCount / totalValid) * 100;

end

%% ===================== STORE =====================

objTransition{i}.EarlyState = earlyState;
objTransition{i}.LateState  = lateState;

objTransition{i}.EarlyName = stateNames{earlyState};
objTransition{i}.LateName  = stateNames{lateState};

objTransition{i}.EarlyConfidence = earlyConfidence;
objTransition{i}.LateConfidence  = lateConfidence;

objTransition{i}.ObjectNumber = i;
objTransition{i}.CellNumber = ncell;
    %% ========================================================
    % CURVATURE + TRANSITION PLOT
    %% ========================================================

    valid = ~isnan(curvatureMat(:,2));

    figure('Position',[100 100 1200 800]);

    subplot(3,2,1)
    plot(curvatureMat(valid,1),...
         curvatureMat(valid,2),...
         'LineWidth',1.5)
    xlabel('Frame')
    ylabel('Mean H')
    title('Mean Curvature')

    subplot(3,2,2)
    plot(curvatureMat(valid,1),...
         curvatureMat(valid,3),...
         'LineWidth',1.5)
    xlabel('Frame')
    ylabel('Gaussian K')
    title('Gaussian Curvature')

    subplot(3,2,3)
    plot(curvatureMat(valid,1),...
         curvatureMat(valid,4),...
         'LineWidth',1.5)
    hold on
    plot(curvatureMat(valid,1),...
         curvatureMat(valid,5),...
         'LineWidth',1.5)
    xlabel('Frame')
    ylabel('Curvature')
    legend('k1','k2')
    title('Principal Curvatures')

    subplot(3,2,4)
    plot(curvatureMat(valid,1),...
         curvatureMat(valid,6),...
         'LineWidth',1.5)
    xlabel('Frame')
    ylabel('R^2')
    title('Fit Quality')

    %% --------------------------------------------------------
    % NEW TRANSITION PLOT
    %
    % Peak = 1
    % Saddle = 2
    % Valley = 3
    %% --------------------------------------------------------
    
    subplot(3,2,5)

    plot(frameCenters,...
         classVec,...
         '-o',...
         'LineWidth',2,...
         'MarkerSize',4)

    ylim([0.5 3.5])

    yticks([1 2 3])

    yticklabels({'Peak','Saddle','Valley'})

    xlabel('Frame')

    ylabel('Shape Class')

    title('Peak ↔ Saddle ↔ Valley Transition')

    grid on
    
    %% --------------------------------------------------------
% EARLY -> LATE STATE
%% --------------------------------------------------------

subplot(3,2,6)

plot([1 2],...
     [earlyState lateState],...
     '-o',...
     'LineWidth',3,...
     'MarkerSize',10,...
     'Color',[0 0.45 0.74]);

xlim([0.8 2.2])

ylim([0.5 4.5])

xticks([1 2])

xticklabels({'First 20 Means',...
             'Last 20 Means'})

yticks([1 2 3 4])

yticklabels({'Peak',...
             'Saddle',...
             'Valley',...
             'Not Fit'})

ylabel('Dominant State')

title({
    ['Early = ' stateNames{earlyState}]
    ['Late = ' stateNames{lateState}]
    })

grid on

    saveas(gcf,...
        fullfile(folderName,...
        sprintf('Object_%02d_CurvatureAndTransition.png',i)));

end

%% ============================================================
% SAVE RESULTS
%% ============================================================

save( ...
    fullfile(folderName,...
    sprintf('CurvatureTimeSeries_%03d.mat',ncell)),...
    'objCurvature',...
    'objClass',...
    'objTransition',...
    'blockSize','xc','yc');

fprintf('\nAnalysis Complete.\n');

cd(olddir);
close all
