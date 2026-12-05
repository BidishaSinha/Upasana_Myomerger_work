clear;clc; close all

olddir=cd('I:\Liveantibody+sted myg\30925\4_80nm\Sample 6\analysis_set_up')

cellNum = 4;   % change this: 1–10

cellStr = sprintf('%03d', cellNum);  

baseName = ['base_' cellStr '_'];

img_myg = imread([baseName 'myg.tif']);% STED
img_fl  = imread([baseName 'fl.tif']); % fluorescence
img_lt  = imread([baseName 'lt.tif']);% lifetime



%% oject selection

imshow (img_myg,[32775 32800]); colormap jet
title('Click object centers, press ENTER when done');
[py,px] = ginputWhite;


%% Lifetime linescans 

l2=5; % half-length of linescan : length will be 2l+1
w2=1; % half width of linescan : width will be 2w+1

eAll2=img_lt;
I=img_myg;

np = numel(px);                % number of objects
[rows, cols] = size(img_lt);   % image size

% Preallocate output matrices
Tscx = nan(np, 2*l2+1);  % horizontal line scan (lifetime)
Tscy = nan(np, 2*l2+1);  % vertical line scan (lifetime)

fscx = nan(np, 2*l2+1);  % horizontal line scan (intensity)
fscy = nan(np, 2*l2+1);  % vertical line scan (intensity)

px = int16(px);  % row indices
py = int16(py);  % column indices

for it = 1:np
    %% --- Horizontal (X) scan ---
    colRange = max(py(it)-l2,1) : min(py(it)+l2, cols);  % columns
    rowRange = max(px(it)-w2,1) : min(px(it)+w2, rows);  % rows
    
    zX = img_lt(rowRange, colRange);          % lifetime image
    Tscx(it, 1:numel(colRange)) = mean(zX,1);  % average over width (rows)
      
        zfX = I(rowRange, colRange);          % intensity image
        fscx(it, 1:numel(colRange)) = mean(zfX,1);
   
    %% --- Vertical (Y) scan ---
    rowRange = max(px(it)-l2,1) : min(px(it)+l2, rows);  % rows
    colRange = max(py(it)-w2,1) : min(py(it)+w2, cols);  % columns
    
    zY = img_lt(rowRange, colRange);
    Tscy(it, 1:numel(rowRange)) = mean(zY,2)';          % average over width (columns)
    
    
        zfY = I(rowRange, colRange);
        fscy(it, 1:numel(rowRange)) = mean(zfY,2)';
end
%% Compute mean line scans

pixelSize = 50;  % nm

meanLineFl = nan(np, 2*l2+1);  % fluorescence
meanLineLt = nan(np, 2*l2+1);  % lifetime

for i = 1:np
    meanLineFl(i,:) = (fscx(i,:) + fscy(i,:)) / 2;  % fluorescence
    meanLineLt(i,:) = (Tscx(i,:) + Tscy(i,:)) / 2;  % lifetime
end

%% Symmetrize lifetime line scans around the center for each object

lineLength = size(meanLineLt,2);
centerIdx = ceil(lineLength/2);      % index of the center pixel

meanLineLtSym = nan(size(meanLineLt));  % preallocate lifetime
meanLineFlSym = nan(size(meanLineFl));  % preallocate fluorescence

for i = 1:np
    % --- Lifetime ---
    leftLt  = meanLineLt(i,1:centerIdx-1);       % left of center
    rightLt = meanLineLt(i,centerIdx+1:end);    % right of center
    rightLtRev = fliplr(rightLt);
    minLenLt = min(numel(leftLt), numel(rightLtRev));
    symSideLt = (leftLt(1:minLenLt) + rightLtRev(1:minLenLt))/2;
    meanLineLtSym(i,:) = [fliplr(symSideLt) meanLineLt(i,centerIdx) symSideLt];
    
    % --- Fluorescence ---
    leftFl  = meanLineFl(i,1:centerIdx-1);       % left of center
    rightFl = meanLineFl(i,centerIdx+1:end);    % right of center
    rightFlRev = fliplr(rightFl);
    minLenFl = min(numel(leftFl), numel(rightFlRev));
    symSideFl = (leftFl(1:minLenFl) + rightFlRev(1:minLenFl))/2;
    meanLineFlSym(i,:) = [fliplr(symSideFl) meanLineFl(i,centerIdx) symSideFl];
end

%% FWHM object wise


FWHM_FlLocal = nan(np,1);

for i = 1:np
    
    FWHM_FlLocal(i) = gaussFWHM_local(meanLineFlSym(i,:), pixelSize);
end

%% only for peripheral clustrs seperate calculation
% pixelSize = 50;
% 
% [numPoints, lineLength] = size(I);
% 
% fwhmVals = NaN(numPoints, 1);   % one FWHM per point
% 
% for k = 1:numPoints
%     line = I(k, :);            % extract 15-pixel symmetry line
%     fwhmVals(k) = gaussFWHM_local(line, pixelSize);
% end

%%
save ('004.mat');
