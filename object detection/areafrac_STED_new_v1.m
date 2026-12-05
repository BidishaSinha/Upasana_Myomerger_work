clear;clc;close all;

I = imread('myg_010.tif');


%% draw mask
% load ('002_2.mat');
figure(2); imshow(I,[32770 32774]); colormap hot;
roi2 = drawfreehand('Color','g');
x1 = roi2.Position(:,1);
y1 = roi2.Position(:,2);
BW = roipoly(I,x1,y1);
[a, b] = size(I);
imshow(BW)
%%
ThreshA = 5; ThreshB=300;%size filter

Iblur = imgaussfilt(I,10);%10 - control_oa
denoisedImage = (I - Iblur);
normImage1 = mat2gray(denoisedImage);
BW22b = im2bw(normImage1,0.005);%% change here %0.014 - control_oa and 0.05 for siRNa
 se = strel('disk',1);BW2b=imfill(BW22b,'holes');se2 = strel('disk',1);
    BW3b=imerode(BW22b, se);BW4b=imdilate(BW3b, se2);BW5b=imfill(BW4b, 'holes');
     bw=BW5b;
    cc = bwconncomp(bw); 
    stats = regionprops(cc,'Area','Eccentricity','PixelIdxList', 'centroid'); 
    idx2 = find(([stats.Area] > ThreshA) & ([stats.Area] <ThreshB)); % THRESH A 
    BW22i = ismember(labelmatrix(cc),idx2); ROI_sel = BW22i;
    ROI_sel(BW == 0) = 0;
  BW1=bwlabeln(ROI_sel);
imtool(ROI_sel)
% roi = regionprops('table',BW1,'Centroid');
stats_M = regionprops(BW1,'all');

cc1 = bwconncomp(BW1); 
roi = regionprops('table',cc1,'Centroid');
stats_M = regionprops(cc1,I,'all','MeanIntensity');
%% 
% cutoff = 10;
% shrink = 0.2;
% BWnew = bwareaopen(ROI_sel,cutoff);
% imshow(BWnew)
% [row, col] = find(BWnew==1);
% inds = boundary( col,row, shrink);
% scatter( col,row, '.'); hold on; plot(col(inds),row(inds), 'color', 'red');
% BWnn = roipoly(BW1,col(inds),row(inds));
% imtool(BWnn);
% bmask = boundarymask(BWnn);
% imtool(imfuse(bmask,BW22b));
% SE = strel("disk",3);
% BWnn1 = imerode(BWnn,SE);
% BWnn2 = (BWnn - BWnn1);
% imshow(BWnn2);
% ROI_sel_myo = ROI_sel;
% ROI_sel_myo(BWnn == 0) = 0;
% imtool(imfuse(BWnn2,ROI_sel_myo));
%% FINAL OBJECT QUANTIFICATION

pixelSize = 0.020;   % micron/pixel

% BW1 = labeled final  objects
% BW   = manually drawn cell ROI

% 1. Object properties

stats = regionprops(cc1, I, ...
    'Area', ...
    'Centroid', ...
    'EquivDiameter', ...
    'MeanIntensity', ...
    'Circularity', ...
    'Perimeter', ...
    'PixelIdxList');

% Number of detected objects
Number_of_objects = numel(stats);


% 2. Equivalent diameter of every object

EquivDiameter_px = [stats.EquivDiameter]';

EquivDiameter_um = EquivDiameter_px * pixelSize;


% 3. Mean intensity of every object

MeanIntensity = [stats.MeanIntensity]';


% 4. Area of every object

ObjectArea_px = [stats.Area]';

ObjectArea_um2 = ObjectArea_px * pixelSize^2;


% 5. Total area covered by all objects

Total_object_pixels = sum(ObjectArea_px);

Total_object_area_um2 = Total_object_pixels * pixelSize^2;


% 6. Cell area

% Number of pixels inside the cell ROI
Total_cell_pixels = sum(BW(:));

% Cell area in square microns
Total_cell_area_um2 = Total_cell_pixels * pixelSize^2;


% 7. Number density

% objects / square micron

Number_density = Number_of_objects / Total_cell_area_um2;


% 8. Area fraction

% Fraction of cell area occupied by detected objects

Area_fraction = Total_object_pixels / Total_cell_pixels;


% Percentage area fraction
Area_fraction_percent = Area_fraction * 100;


% 9. Overall mean intensity

Mean_intensity_all_objects = mean(MeanIntensity);


% 10. Total intensity of all objects

% Total intensity = sum of pixel intensities belonging to
% all detected objects

TotalIntensity = 0;

for k = 1:Number_of_objects
    TotalIntensity = TotalIntensity +sum(double(I(stats(k).PixelIdxList)));
end


% 11. Display summary

fprintf('\n========== CAV OBJECT ANALYSIS ==========\n');

fprintf('Number of objects              = %d\n', ...
    Number_of_objects);

fprintf('Cell area                      = %.4f um^2\n', ...
    Total_cell_area_um2);

fprintf('Total object area              = %.4f um^2\n', ...
    Total_object_area_um2);

fprintf('Number density                 = %.6f objects/um^2\n', ...
    Number_density);

fprintf('Area fraction                  = %.6f\n', ...
    Area_fraction);

fprintf('Area fraction                  = %.2f %%\n', ...
    Area_fraction_percent);

fprintf('Mean object intensity          = %.4f\n', ...
    Mean_intensity_all_objects);

fprintf('Total object intensity         = %.4f\n', ...
    TotalIntensity);

fprintf('Mean equivalent diameter       = %.4f um\n', ...
    mean(EquivDiameter_um));



%%
 save ('ethanol_001.mat');
