close all; imtool close all;
clear;clc;
l = 2;
con = imread('I:\OA_flipTR_2\20925\24hr\OA1\1\Sample 5\Overview 1 - Image 1 - 12_43_59 - eGFP.ome.tiff');
life = imread('I:\OA_flipTR_2\20925\24hr\OA1\1\Sample 5\Overview 1 - Image 1 - 12_43_59 - eGFP lifetime.ome.tiff');
imshow(con, [2 600]);colormap jet;
roi1 = drawrectangle('Color','r');
Icrop_con = imcrop(con,roi1.Position);
Icrop_life = imcrop(life,roi1.Position);
figure(2); imshow(Icrop_con,[2 600]); colormap jet;
% roi2 = drawfreehand('Color','r');
% x1 = roi2.Position(:,1);
% y1 = roi2.Position(:,2);
% BW2 = roipoly(Icrop_con,x1,y1);
% [a, b] = size(Icrop_con);
%%
% imshow (Icrop_con,[]);colormap jet;
%  ThreshA=200;ThreshB=200000;
 Iblur2 = imgaussfilt(Icrop_con,10);%10
denoisedImage2 = (Icrop_con - Iblur2);
normImage2 = mat2gray(denoisedImage2);
BWm1 = im2bw(normImage2,0.20); %% Change threshold accordingly - intensity Flip, 0.35 -control, 0.25 OA
BWm1= imfill (BWm1,'holes');
imtool(BWm1);
ROI_membrane = bwareaopen(BWm1,100);
imshow(ROI_membrane);
mask1= double(ROI_membrane);
imshow(mask1);
[x,t]= size (mask1);
for i = 1 : x
    for j = 1 : t
        if mask1(i,j) == 0
          mask (i,j)= NaN;
        else
          mask(i,j)= 1;
        end
    end
end
figure (3);imshow (mask);
%% visualisation
working_con = double(Icrop_con).*mask;
working_lt= double(Icrop_life).*mask;
figure(4); imshow(working_con,[2 400]); colormap jet;title("Intensity");colorbar;
figure(5); imshow(working_lt,[3E-9 4E-9]); colormap jet;title("Lifetime");colorbar;
%% Mean from cell
 A=working_con(:);B=working_lt(:);
 Ithresh = 100;
 IthreshB=450;
 Mean_intensity_cell =nanmedian(A((working_con>Ithresh)));
%  Mean_lifetime_cell =nanmedian(B((working_con>Ithresh)));
 Mean_lifetime_cell =nanmedian(B((working_con>Ithresh)&(working_con<IthreshB)));

 %%
  save ('001.mat');
 




