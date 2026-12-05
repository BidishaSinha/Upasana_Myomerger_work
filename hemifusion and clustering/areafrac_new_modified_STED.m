clear;clc;close all;

I = imread('contact_002.tif');
filename = 'contact_002.tif';
I2 = imread(filename);

% Extract number from filename
[~, name, ~] = fileparts(filename);   % name = 'actin_001'

% imtool(I,[32768 32792])

%% draw mask
% load ('002_2.mat');
figure(2); imshow(I2,[32760 32800]); colormap hot;
roi2 = drawfreehand('Color','g');
x1 = roi2.Position(:,1);
y1 = roi2.Position(:,2);
BW = roipoly(I,x1,y1);
[a, b] = size(I);
imtool(BW)
%%
% % bmask = boundarymask(BW);
ThreshA = 7; ThreshB=300;%size filter
ThreshI=   32772.000000; % scaled 16 bit value 2 as   0 = 32768.000000
Iblur = imgaussfilt(I,4);%10 - control_oa
denoisedImage = (I - Iblur);
normImage1 = mat2gray(denoisedImage);
BW22b = im2bw(normImage1,0.014);%% change here %0.014 - control_oa and 0.05 for siRNa
 se = strel('disk',1);BW2b=imfill(BW22b,'holes');se2 = strel('disk',1);
    BW3b=imerode(BW2b, se);BW4b=imdilate(BW3b, se2);BW5b=imfill(BW4b, 'holes');
     bw=BW5b;
    cc = bwconncomp(bw); 
    statsI = regionprops(cc,I,'MeanIntensity');   
    stats = regionprops(cc,'Area','Eccentricity','PixelIdxList', 'centroid'); 
    idx2 = find(([stats.Area] > ThreshA) & ([stats.Area] <ThreshB) & ([statsI.MeanIntensity] >ThreshI) ); % size plus intensity 
    BW22i = ismember(labelmatrix(cc),idx2); ROI_sel = BW22i;
    ROI_sel(BW == 0) = 0;
  BW1=bwlabeln(ROI_sel);
imshow(ROI_sel)
roi = regionprops('table',BW1,'Centroid');
stats_M = regionprops(BW1,'all');
%% 
cutoff = 1;
shrink = 0.5;
BWnew = bwareaopen(ROI_sel,cutoff);
imshow(BWnew)
[row, col] = find(BWnew==1);
inds = boundary( col,row, shrink);
scatter( col,row, '.'); hold on; plot(col(inds),row(inds), 'color', 'red');
BWnn = roipoly(BW22b,col(inds),row(inds));
imtool(BWnn);
bmask = boundarymask(BWnn);
imtool(imfuse(bmask,BW22b));
SE = strel("disk",3);
BWnn1 = imerode(BWnn,SE);
BWnn2 = (BWnn - BWnn1);
imshow(BWnn2);
ROI_sel_myo = ROI_sel;
ROI_sel_myo(BWnn == 0) = 0;
imtool(imfuse(BWnn2,ROI_sel_myo));
%%

roi_actual_centroid= regionprops('table',ROI_sel_myo,'Centroid');
roi_actual = regionprops('table',ROI_sel_myo,'all');
roi_area_cen = regionprops('table',ROI_sel_myo,'area','Centroid','Circularity','EquivDiameter');
[x,t] = size(ROI_sel_myo);
% selected roi is found out,next we have to calculate the area
[m,n] = size(BWnn);
count = 0;
for i = 1 : m
    for j = 1 : n
        if BWnn(i,j) == 1
         count = count + 1;
        end
    end
end
Total_area_of_cell = count*(0.040*0.040);
Number_density = (x/Total_area_of_cell);
% Number density has been found now letz calulate area density
[m1,n1] = size(ROI_sel_myo);
count1 = 0;
for k = 1 : m1
    for l = 1 : n1
        if ROI_sel_myo(k,l) == 1
         count1 = count1 + 1;
        end
    end
end
Area_density = count1/count;
 props = regionprops(ROI_sel_myo, I, 'MeanIntensity');
 allIntensities = [props.MeanIntensity]';% for mean intensity of all objects
%%
% for finding the average distance between rois'
% converting table to array first
% A_roi = table2array(roi_area_cen);
% A = table2array(roi_actual_centroid);
% [m2,n2] = size(A);
% D = pdist(A);
% [t1,t2] = size(D);
% Sum1 = (sum(D));
% Av_dist_px = (Sum1/t2);
% Av_dist_um = Av_dist_px * 0.020;
% dist_px = min_dist(A_roi(:,2:3));
% Min_av_dis = (dist_px*0.020);% in micron
% Median_circularity = median(A_roi(:,4));
% Median_equiv_d= median(A_roi(:,5));% pixel wise
% Median_equivdiameter = (Median_equiv_d*0.020);% in micron
% %%
% median_Min_av_dis = median (Min_av_dis);
% median_allIntensities = median (allIntensities);
% sd_allIntensities= std(allIntensities);
% sd_Min_av_dis = std (Min_av_dis);
% Area = (A_roi(:,1)*0.020*0.020);
% median_area = median (Area);
% sd_area = std (Area);

%%
% I3 = imread('average_projection_001.tif');
% Average_projection = double(I3) .* double(BWnn);
% I4 = imread('total_projection_001.tif');
% Total_projection =  double(I4) .* double(BWnn);
% 
% average_projection_mean = mean (Average_projection(:));
% average_projection_sum = sum (Average_projection(:));
% total_projection_mean = mean (Total_projection(:));
% total_projection_sum = sum (Total_projection(:));

%%
save(['results_contact' filename(end-6:end-4) '.mat']);
%%

% % Define your desired base folder 
% base_folder = 'I:\MYG_ACTIN_STED';  
% % Create results folder
% results_folder = 'results_output_for_all2D';
% 
% if ~exist(results_folder, 'dir')
%     mkdir(results_folder);
% end
% 
% % Create full file path
% save_filename = fullfile(results_folder, ['results_' filename(end-6:end-4) '.mat']);
% 
% % Save into that folder
% save(save_filename);
%%
% Full path to your existing folder
results_folder = 'O:\hemifusion_myg 3d\results_output_for_all2D';  % change this

% Create full file path
save_filename = fullfile(results_folder, ['results_' filename(end-6:end-4) '.mat']);

% Save file
save(save_filename);