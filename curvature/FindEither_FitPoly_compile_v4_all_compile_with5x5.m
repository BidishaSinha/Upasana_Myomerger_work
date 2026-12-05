% clc;
% clear;

%% ================= LOAD DATA =================

olddir = cd('J:\NIKON_MYOTUBE_upasana_IRM_c2c12\irm-tirf repeat 3\early\24hr\relvsSD\only centre\all');

ncell = 28;

%% ---- Create folder based on ncell ----

folderName = ['rep_5x5' num2str(ncell,"%03d")];

if ~exist(folderName,'dir')
    mkdir(folderName);
end

nameImg = [num2str(ncell,"%03d") '.tif'];
nameRel = ['rel_' num2str(ncell,"%03d") '.mat'];
namesd  = ['sd_' num2str(ncell,"%03d") '.mat'];

I = imread(nameImg);

R = load(nameRel);
S = load(namesd);

RelH = R.(['rel_' num2str(ncell,"%03d")]);
Sd   = S.(['sd_' num2str(ncell,"%03d")]);

Z = RelH;

%% ================= SEGMENTATION =================

% Iblur = imgaussfilt(I,10);
% 
% BW = imbinarize(mat2gray(I - Iblur),0.08);
% 
% BW = imfill(BW,'holes');
% BW = imerode(BW,strel('disk',1));
% BW = imdilate(BW,strel('disk',1));
% BW = bwareaopen(BW,6);
% 
% LL = bwlabel(BW);

figure;
imshow(LL);
title('Labeled objects');

%% ================= REGION PROPERTIES =================

stats_U = regionprops(LL,I,'Area','Centroid','WeightedCentroid','MeanIntensity','Eccentricity','EquivDiameter');

nAll = numel(stats_U);

%% ================= MANUAL SELECTION =================

figure;
imshow(LL);
hold on

C = cat(1,stats_U.Centroid);

% title('Click objects, press ENTER');
% [yc,xc] = ginputWhite;
%
% selIdx = false(nAll,1);
%
for k = 1:numel(xc)
    d = hypot(C(:,1)-xc(k),C(:,2)-yc(k));
    [~,idx] = min(d);
    selIdx(idx) = true;
end

stats_U = stats_U(selIdx);

nObj = numel(stats_U);

%% ================= PARAMETERS =================

px = 65;                 % nm per pixel

patchSize = 5;
halfSize  = floor(patchSize/2);

%% ===== RADIAL SYMMETRY PARAMETERS =====

bigSize = 15;                    % 31x31 patch
patchSizeBig = 2*bigSize + 1;

angles = [0, pi/4, pi/2, 3*pi/4];
nAngles = numel(angles);

lineLength = patchSizeBig;
centerLine = bigSize + 1;

%% ================= STORAGE =================

results = struct();

peakGroup   = [];
valleyGroup = [];
saddleGroup = [];

%% ================= LOOP OVER OBJECTS =================

for i = 1:nObj

    wc = stats_U(i).WeightedCentroid;

    cx = round(wc(1));
    cy = round(wc(2));

    %% ---- Boundary check for 5x5 fitting patch ----

    if cx-halfSize < 1 || cy-halfSize < 1 || ...
       cx+halfSize > size(Z,2) || ...
       cy+halfSize > size(Z,1)

        continue

    end

    %% ---- Extract 5x5 patch ----

    Zpatch = Z(cy-halfSize:cy+halfSize,...
               cx-halfSize:cx+halfSize);

    %% ---- Mean subtraction ----

    Zp = Zpatch - mean(Zpatch(:));

    %% ---- Coordinate system ----

    [X,Y] = meshgrid(-halfSize:halfSize,...
                     -halfSize:halfSize);

    X = X * px;
    Y = Y * px;

    %% ---- Flatten ----

    x = X(:);
    y = Y(:);
    z = Zp(:);

    %% ---- Design matrix ----
    % z = a + b*x^2 + c*x*y + d*y^2 + e*x + f*y

    A = [ones(size(x)), x.^2, x.*y,y.^2,x,y];

    %% ---- Least squares fit ----

    coeff = A \ z;

    a = coeff(1);
    b = coeff(2);
    c = coeff(3);
    d = coeff(4);
    e = coeff(5);
    f = coeff(6);
    %% ================= HESSIAN =================

    H = [2*b, c;
         c, 2*d];

    %% ================= PRINCIPAL CURVATURES =================

    eigvals = eig(H);

    k1 = eigvals(1);
    k2 = eigvals(2);

    %% ================= CURVATURE METRICS =================

    K = det(H);          % Gaussian curvature

    Hmean = trace(H)/2;  % Mean curvature

    %% ================= STORE FIT RESULTS =================

    results(i).centroid = wc;
    results(i).coeff    = coeff;

    results(i).k1 = k1;
    results(i).k2 = k2;

    results(i).K     = K;
    results(i).Hmean = Hmean;

    %% ================= FITTED VALUES =================

    z_fit_vec = A * coeff;

    Zfit_patch = reshape(z_fit_vec,...
                         patchSize,...
                         patchSize);

    %% ================= R² =================

    SS_res = sum((z - z_fit_vec).^2);

    SS_tot = sum((z - mean(z)).^2);

    R2 = 1 - (SS_res / SS_tot);

    %% ================= RESIDUAL =================

    residual = Zp - Zfit_patch;

    %% ================= SMOOTH FITTED SURFACE =================

    [Xs,Ys] = meshgrid( ...
        linspace(-halfSize,halfSize,30));

    Xs_nm = Xs * px;
    Ys_nm = Ys * px;

    Zfit = a + ...
           b*Xs_nm.^2 + ...
           c*Xs_nm.*Ys_nm + ...
           d*Ys_nm.^2 + ...
           e*Xs_nm + ...
           f*Ys_nm;

    %% ================= PATCH CENTRE =================

    xc = 0;
    yc = 0;

    zc = Zp(halfSize+1,...
            halfSize+1);

    %% ================= FITTED PATCH AGAIN =================

    z_fit_vec = A * coeff;

    Zfit_patch = reshape(z_fit_vec,...
                         patchSize,...
                         patchSize);

    %% ================= R² AGAIN =================

    SS_res = sum((z - z_fit_vec).^2);

    SS_tot = sum((z - mean(z)).^2);

    R2 = 1 - (SS_res / SS_tot);

    %% ================= CENTRE =================

    xc = 0;
    yc = 0;

    zc = Zp(halfSize+1,...
            halfSize+1);

    %% ================= 31×31 PATCH EXTRACTION =================

    cx = round(wc(1));
    cy = round(wc(2));

    if cx-bigSize < 1 || ...
       cy-bigSize < 1 || ...
       cx+bigSize > size(Z,2) || ...
       cy+bigSize > size(Z,1)

        continue

    end

    %% ---- RelH patch ----

    Zbig = Z(cy-bigSize:cy+bigSize,...
             cx-bigSize:cx+bigSize);

    %% ---- SD patch ----

    Sbig = Sd(cy-bigSize:cy+bigSize,...
              cx-bigSize:cx+bigSize);
   %% ---- I patch ----
          Ibig = I(cy-bigSize:cy+bigSize,...
              cx-bigSize:cx+bigSize);
           
    %% ================= COORDINATES FOR 31×31 PATCH =================

    [Xb,Yb] = meshgrid(-bigSize:bigSize);

    Xb = Xb * px;
    Yb = Yb * px;

    %% ================= EMBED 5×5 FIT INTO 31×31 =================

    Zfit_big = nan(patchSizeBig);

    centerPatch = bigSize + 1;

    offset = halfSize;

    Zfit_big(centerPatch-offset:centerPatch+offset,centerPatch-offset:centerPatch+offset) = Zfit_patch;
    %% ================= RADIAL SYMMETRY =================
N = patchSizeBig;
center = centerLine;

profZ = nan(nAngles, lineLength);
profS = nan(nAngles, lineLength);
profI = nan(nAngles, lineLength);
%% ================= RADIAL LINE EXTRACTION =================

for t = 1:nAngles

    theta = angles(t);

    dx = cos(theta);
    dy = sin(theta);

    % ---- boundary-to-boundary line in square ----
    tvals = [];

    if abs(dx) > 1e-12
        tvals = [tvals, (1 - center)/dx, (N - center)/dx];
    end

    if abs(dy) > 1e-12
        tvals = [tvals, (1 - center)/dy, (N - center)/dy];
    end

    tmin = min(tvals);
    tmax = max(tvals);

    tline = linspace(tmin, tmax, lineLength);

    xline = center + tline * dx;
    yline = center + tline * dy;

    % ---- STORE PROFILES ----
    profZ(t,:) = improfile(Zbig, xline, yline, lineLength, 'bilinear')';
    profS(t,:) = improfile(Sbig, xline, yline, lineLength, 'bilinear')';
    profI(t,:) = improfile(Ibig, xline, yline, lineLength, 'bilinear')';

end

%% ================= SYMMETRY ENFORCEMENT =================

symZ = profZ;
symS = profS;
symI = profI;

for t = 1:nAngles

    for d = 1:floor(lineLength/2)

        % ---- Z symmetry ----
        leftZ  = profZ(t, center - d);
        rightZ = profZ(t, center + d);

        mZ = mean([leftZ rightZ], 'omitnan');

        symZ(t, center - d) = mZ;
        symZ(t, center + d) = mZ;

        % ---- S symmetry ----
        leftS  = profS(t, center - d);
        rightS = profS(t, center + d);

        mS = mean([leftS rightS], 'omitnan');

        symS(t, center - d) = mS;
        symS(t, center + d) = mS;
        
         % ---- I symmetry ----
        leftI  = profI(t, center - d);
        rightI = profI(t, center + d);

        mI = mean([leftI rightI], 'omitnan');

        symI(t, center - d) = mI;
        symI(t, center + d) = mI;

    end

    % keep center unchanged
    symZ(t, center) = profZ(t, center);
    symS(t, center) = profS(t, center);
    symI(t, center) = profI(t, center);

end

%% ================= RADIAL AVERAGING =================

radialZ = mean(symZ, 1, 'omitnan');
radialS = mean(symS, 1, 'omitnan');
radialI = mean(symI, 1, 'omitnan');
%% ================= BASELINE NORMALIZATION =================

radialZ = radialZ - mean(Zbig(:), 'omitnan');
radialS = radialS - mean(Sbig(:), 'omitnan');
radialI = radialI - mean(Ibig(:), 'omitnan');
%% ================= STORE RESULTS =================

objData.radialZ = radialZ;
objData.radialS = radialS;
objData.radialI = radialI;

objData.profZ = profZ;
objData.profS = profS;
objData.profI = profI;

objData.symZ = symZ;
objData.symS = symS;
objData.symI = symI;

objData.radialDistance = (-bigSize:bigSize) * px;

    %% ================= VISUALIZATION =================
    % ---- Match original visualization offset ----

    Zbig = Zbig - mean(Zpatch(:));
    figure;

    % ---- large real surface ----
    h1 = surf(Xb,Yb,Zbig);

    set(h1,...
        'EdgeColor','none',...
        'FaceAlpha',0.25);

    hold on;

    % ---- fitted surface embedded ----
    h2 = mesh(Xb,Yb,Zfit_big);

    set(h2,...
        'EdgeColor','m',...
        'FaceColor','none',...
        'LineWidth',1.5);

    % ---- centroid ----
    scatter3(0,...
             0,...
             Zbig(bigSize+1,bigSize+1),...
             100,...
             'r',...
             'filled');

    colormap turbo;
    colorbar;

    view(45,30);

    axis tight;
    grid on;

    xlabel('X (nm)',...
        'FontSize',16,...
        'FontWeight','bold');

    ylabel('Y (nm)',...
        'FontSize',16,...
        'FontWeight','bold');

    zlabel('Z',...
        'FontSize',16,...
        'FontWeight','bold');

    set(gca,...
        'FontSize',14,...
        'LineWidth',1.2);
    %% ================= 5×5 REGION VISUALIZATION =================

% Coordinates for the central 5×5 patch
[X5,Y5] = meshgrid(-halfSize:halfSize);
X5 = X5 * px;
Y5 = Y5 * px;

% Central 5×5 from the real surface
Z5 = Zbig(centerPatch-offset:centerPatch+offset,...
          centerPatch-offset:centerPatch+offset);

figure;

% Real 5×5 surface
h1 = surf(X5,Y5,Z5);
set(h1,...
    'EdgeColor','none',...
    'FaceAlpha',0.35);

hold on

% Quadratic fitted surface
h2 = mesh(X5,Y5,Zfit_patch);
set(h2,...
    'EdgeColor','m',...
    'FaceColor','none',...
    'LineWidth',2);

% Centroid
scatter3(0,0,Z5(halfSize+1,halfSize+1),...
         120,'r','filled');

colormap turbo
colorbar

view(45,30)
axis tight
grid on

xlabel('X (nm)','FontSize',16,'FontWeight','bold')
ylabel('Y (nm)','FontSize',16,'FontWeight','bold')
zlabel('Z','FontSize',16,'FontWeight','bold')

set(gca,...
    'FontSize',14,...
    'LineWidth',1.2)

title(sprintf('5×5 Patch  |  R^2 = %.3f',R2))

    %% ---- SAVE FIGURE ----

    figName = fullfile( ...
        folderName,...
        ['Object_in' num2str(i,'%02d') '.png']);

    saveas(gcf,figName);

    %% ---- TITLE ----

    title({ ...
        ['Object ' num2str(i)], ...
        ['R^2 = ' num2str(R2,4)], ...
        ['k1 = ' num2str(k1,4) ...
        ', k2 = ' num2str(k2,4)], ...
        ['Gaussian K = ' num2str(K,4)], ...
        ['Mean H = ' num2str(Hmean,4)] });

    %% ================= OBJECT DATA =================

    objData.Hmean = Hmean;
    objData.K     = K;
    objData.R2    = R2;

    objData.EquivDiameter = ...
        stats_U(i).EquivDiameter;

    objData.MeanIntensity = ...
        stats_U(i).MeanIntensity;
     objData.Eccentricity = ...
        stats_U(i).Eccentricity;
    objData.Centroid = wc;

    objData.k1 = k1;
    objData.k2 = k2;

    %% ================= CLASSIFICATION =================

    tol = 1e-6;

    if (k1 < -tol) && (k2 < -tol)

        % Peak (dome)

        peakGroup = [peakGroup; objData];

    elseif (k1 > tol) && (k2 > tol)

        % Valley (bowl)

        valleyGroup = [valleyGroup; objData];

    else

        % Saddle

        saddleGroup = [saddleGroup; objData];

    end

end
%% ================= SAVE RESULTS =================

save(['curvature_groups_all' ...
    num2str(ncell,'%03d') '.mat'], ...
    'peakGroup', ...
    'valleyGroup', ...
    'saddleGroup', ...
    'results');
close all;
%% ================= COLLATE RADIAL PROFILES =================

% ---- Peak ----
nP = numel(peakGroup);

peak_radialZ = nan(nP, 31);
peak_radialS = nan(nP, 31);

for i = 1:nP
    peak_radialZ(i,:) = peakGroup(i).radialZ;
    peak_radialS(i,:) = peakGroup(i).radialS;
end

% ---- Valley ----
nV = numel(valleyGroup);

valley_radialZ = nan(nV, 31);
valley_radialS = nan(nV, 31);

for i = 1:nV
    valley_radialZ(i,:) = valleyGroup(i).radialZ;
    valley_radialS(i,:) = valleyGroup(i).radialS;
end

% ---- Saddle ----
nS = numel(saddleGroup);

saddle_radialZ = nan(nS, 31);
saddle_radialS = nan(nS, 31);

for i = 1:nS
    saddle_radialZ(i,:) = saddleGroup(i).radialZ;
    saddle_radialS(i,:) = saddleGroup(i).radialS;
end
save(['radial_profiles_collected' ...
    num2str(ncell,'%03d') '.mat'], ...
    'peak_radialZ','peak_radialS', ...
    'valley_radialZ','valley_radialS', ...
    'saddle_radialZ','saddle_radialS');
%% ================= HELPER FUNCTION =================
function [xline, yline] = squareLine(center, theta, N)

dx = cos(theta);
dy = sin(theta);

tvals = [];

% avoid divide-by-zero issues
if abs(dx) > 1e-12
    tvals = [tvals, (1 - center)/dx, (N - center)/dx];
end

if abs(dy) > 1e-12
    tvals = [tvals, (1 - center)/dy, (N - center)/dy];
end

tmin = min(tvals);
tmax = max(tvals);

t = linspace(tmin, tmax, 100);  % smooth line for visualization

xline = center + t * dx;
yline = center + t * dy;

end