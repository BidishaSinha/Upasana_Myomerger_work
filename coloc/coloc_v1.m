clear;
clc;
close all;

%% ================= LOAD IMAGES =================

I1 = int16(imread('myg_006.tif'));
I2 = int16(imread('cathrin_006.tif'));

% Convert once for safe processing (IMPORTANT)
I1d = double(I1);
I2d = double(I2);

%% ================= DRAW MASK =================

figure(2);
imshow(I2d,[]);
colormap hot;

roi2 = drawfreehand('Color','g');
x1 = roi2.Position(:,1);
y1 = roi2.Position(:,2);

BW = roipoly(I2d, x1, y1);

[a,b] = size(I2d);

imtool(BW);

%% ================= OBJECT DETECTION I1 =================

ThreshA = 5;
ThreshB = 300;
ThreshI = 2;

% background subtraction (DOUBLE SPACE)
Iblur = imgaussfilt(I1d,10);
denoisedImage = I1d - Iblur;

normImage1 = mat2gray(denoisedImage);

BW22b = im2bw(normImage1, 0.2);

se = strel('disk',1);
BW3b = imerode(BW22b, se);
BW4b = imdilate(BW3b, se);

bw = BW4b;

cc = bwconncomp(bw);

statsI = regionprops(cc, I1d, 'MeanIntensity');
stats  = regionprops(cc, 'Area','Eccentricity','PixelIdxList','Centroid');

idx2 = find( ...
    ([stats.Area] > ThreshA) & ...
    ([stats.Area] < ThreshB) & ...
    ([statsI.MeanIntensity] > ThreshI));

BW22i = ismember(labelmatrix(cc), idx2);

ROI_sel = BW22i;
ROI_sel(BW == 0) = 0;

BW1 = bwlabeln(ROI_sel);
cc2 = bwconncomp(BW1);

stats_M_I1 = regionprops(cc2, I1d, 'all', 'MeanIntensity');

ROI_sel_myo_I1 = ROI_sel;

figure;
imshow(ROI_sel_myo_I1);
title('I1 detected objects');
%% ================= OBJECT DETECTION I2 =================

ThreshA = 5;
ThreshB = 1000;
ThreshI = 2;

Iblur = imgaussfilt(I2d,10);
denoisedImage = I2d - Iblur;

normImage1 = mat2gray(denoisedImage);

BW22b = im2bw(normImage1, 0.2);

se = strel('disk',1);
BW3b = imerode(BW22b, se);
BW4b = imdilate(BW3b, se);

bw = BW4b;

cc = bwconncomp(bw);

statsI = regionprops(cc, I2d, 'MeanIntensity');
stats  = regionprops(cc, 'Area','Eccentricity','PixelIdxList','Centroid');

idx2 = find( ...
    ([stats.Area] > ThreshA) & ...
    ([stats.Area] < ThreshB) & ...
    ([statsI.MeanIntensity] > ThreshI));

BW22i = ismember(labelmatrix(cc), idx2);

ROI_sel = BW22i;
ROI_sel(BW == 0) = 0;

BW1 = bwlabeln(ROI_sel);
cc2 = bwconncomp(BW1);

stats_M_I2 = regionprops(cc2, I2d, 'all', 'MeanIntensity');

ROI_sel_myo_I2 = ROI_sel;

figure;
imshow(ROI_sel_myo_I2);
title('I2 detected objects');

%% ================= COLOCALIZATION =================

m1 = ROI_sel_myo_I1;
m2 = ROI_sel_myo_I2;

[rows, cols] = size(m1);

tiff3 = zeros(rows, cols);

for k = 1:rows
    for j = 1:cols
        if m1(k,j) == 1 && m2(k,j) == 1
            tiff3(k,j) = 1;
        end
    end
end

figure;
imshowpair(m1, m2, 'falsecolor', 'ColorChannels', [1 2 2]);
title('Colocalization');

CC3 = bwconncomp(tiff3);
props3 = regionprops(CC3,'all');

%% ================= COLOCALIZATION PERCENT =================

nI1 = numel(stats_M_I1);
nI2 = numel(stats_M_I2);
nColoc = numel(props3);

percent_coloc_I1 = (nColoc / nI1) * 100;
percent_coloc_I2 = (nColoc / nI2) * 100;

fprintf('\n--- COLOCALIZATION ---\n');
fprintf('I1: %.2f %%\n', percent_coloc_I1);
fprintf('I2: %.2f %%\n', percent_coloc_I2);

%% ================= NUMBER DENSITY =================

pixel_size = 30; % nm
pixel_area = pixel_size^2;

total_area_nm2 = rows * cols * pixel_area;

CC_I1 = bwconncomp(m1);
CC_I2 = bwconncomp(m2);

nI1 = CC_I1.NumObjects;
nI2 = CC_I2.NumObjects;

density_I1 = nI1 / total_area_nm2;
density_I2 = nI2 / total_area_nm2;

fprintf('\n--- DENSITY ---\n');
fprintf('I1 density: %.6e\n', density_I1);
fprintf('I2 density: %.6e\n', density_I2);

%% ================= RANDOMIZATION (I1 OBJECTS) =================

BW_mask = BW;
rand_I1 = zeros(size(m1));

CC_I1 = bwconncomp(m1);

max_attempts = 50;

for i = 1:CC_I1.NumObjects

    pixels = CC_I1.PixelIdxList{i};
    [r,c] = ind2sub(size(m1), pixels);

    r0 = r - min(r) + 1;
    c0 = c - min(c) + 1;

    obj_h = max(r0);
    obj_w = max(c0);

    for attempt = 1:max_attempts

        base_r = randi([1 rows-obj_h+1]);
        base_c = randi([1 cols-obj_w+1]);

        rr = base_r + r0 - 1;
        cc = base_c + c0 - 1;

        ind = sub2ind(size(m1), rr, cc);

        if all(BW_mask(ind))
            rand_I1(ind) = 1;
            break;
        end
    end
end

ccrand = bwconncomp(rand_I1);
srand = regionprops(ccrand,'all');

fprintf('\nRandom objects placed: %d\n', ccrand.NumObjects);
%% ================= CENTROID DISTANCES =================

centroids_I1 = cat(1, stats_M_I1.Centroid);
centroids_I2 = cat(1, stats_M_I2.Centroid);

n1 = size(centroids_I1,1);
n2 = size(centroids_I2,1);

dist_matrix = zeros(n1,n2);

for i = 1:n1
    for j = 1:n2
        dx = centroids_I1(i,1) - centroids_I2(j,1);
        dy = centroids_I1(i,2) - centroids_I2(j,2);
        dist_matrix(i,j) = sqrt(dx^2 + dy^2);
    end
end

pixel_size = 30; % nm

min_centroid_I1 = min(dist_matrix,[],2) * pixel_size;
min_centroid_I2 = min(dist_matrix,[],1) * pixel_size;

median_I1 = median(min_centroid_I1);
median_I2 = median(min_centroid_I2);

%% ================= EDGE DISTANCES =================

D_I2 = bwdist(m2);
CC_I1 = bwconncomp(m1);

edge_dist_I1 = zeros(CC_I1.NumObjects,1);

for i = 1:CC_I1.NumObjects
    edge_dist_I1(i) = min(D_I2(CC_I1.PixelIdxList{i}));
end

edge_dist_I1_nm = edge_dist_I1 * pixel_size;

D_I1 = bwdist(m1);
CC_I2 = bwconncomp(m2);

edge_dist_I2 = zeros(CC_I2.NumObjects,1);

for i = 1:CC_I2.NumObjects
    edge_dist_I2(i) = min(D_I1(CC_I2.PixelIdxList{i}));
end

edge_dist_I2_nm = edge_dist_I2 * pixel_size;

%% ================= RANDOM EDGE DISTANCES =================

D_I2 = bwdist(m2);

CC_rand = bwconncomp(rand_I1);
edge_dist_rand = zeros(CC_rand.NumObjects,1);

for i = 1:CC_rand.NumObjects
    edge_dist_rand(i) = min(D_I2(CC_rand.PixelIdxList{i}));
end

edge_dist_rand_nm = edge_dist_rand * pixel_size;

%% ================= PLOTS =================

figure;
histogram(min_centroid_I1,30,'FaceColor','r'); hold on;
histogram(edge_dist_I1_nm,30,'FaceColor','b');
legend('Centroid distance','Edge distance');
title('Real spatial distribution');

figure;
histogram(edge_dist_I1_nm,30,'FaceColor','b'); hold on;
histogram(edge_dist_rand_nm,30,'FaceColor','k');
legend('Real','Random');
title('Edge distance comparison');

figure;
histogram(min_centroid_I1,30,'FaceColor','r'); hold on;
histogram(min_centroid_I2,30,'FaceColor','g');
legend('I1','I2');
title('Centroid distances');

%% ================= ASSOCIATION METRICS =================

threshold_nm = 20;

assoc_centroid_real = sum(min_centroid_I1 < threshold_nm) / n1 * 100;
assoc_centroid_real_I2 = sum(min_centroid_I2 < threshold_nm) / n2 * 100;
assoc_centroid_rand = sum(edge_dist_rand_nm < threshold_nm) / numel(edge_dist_rand_nm) * 100;

assoc_edge_real = sum(edge_dist_I1_nm < threshold_nm) / n1 * 100;
assoc_edge_rand = sum(edge_dist_rand_nm < threshold_nm) / numel(edge_dist_rand_nm) * 100;

fprintf('\n--- ASSOCIATION ---\n');
fprintf('Centroid Real I1: %.2f%%\n', assoc_centroid_real);
fprintf('Centroid Real I2: %.2f%%\n', assoc_centroid_real_I2);
fprintf('Centroid Random: %.2f%%\n', assoc_centroid_rand);
fprintf('Edge Real: %.2f%% | Random: %.2f%%\n', assoc_edge_real, assoc_edge_rand);

%% ================= LINE SCAN (PEAK SHIFT) =================

pixel_size_nm = 30;
half_len = 15;
line_len = 2*half_len + 1;

peak_shift_nm = [];

for i = 1:CC_I1.NumObjects

    c1 = stats_M_I1(i).Centroid;

    min_d = inf;
    best_j = 1;

    for j = 1:CC_I2.NumObjects
        c2 = stats_M_I2(j).Centroid;
        d = sqrt((c1(1)-c2(1))^2 + (c1(2)-c2(2))^2);

        if d < min_d
            min_d = d;
            best_j = j;
        end
    end

    c2 = stats_M_I2(best_j).Centroid;

    vec = c1 - c2;
    if norm(vec) == 0
        continue;
    end

    unit_vec = vec / norm(vec);

    t = -half_len:half_len;

    x_line = c1(1) + t * unit_vec(1);
    y_line = c1(2) + t * unit_vec(2);

    I1_profile = interp2(I1d, x_line, y_line, 'linear', 0);
    I2_profile = interp2(I2d, x_line, y_line, 'linear', 0);

    if max(I1_profile) == 0 || max(I2_profile) == 0
        continue;
    end

    center_window = 10:22;

    [~, p1] = max(I1_profile(center_window));
    [~, p2] = max(I2_profile(center_window));

    p1 = p1 + center_window(1) - 1;
    p2 = p2 + center_window(1) - 1;

    shift_pix = p1 - p2;
    peak_shift_nm(end+1,1) = shift_pix * pixel_size_nm;
end

figure;
histogram(peak_shift_nm,30,'FaceColor','k');
title('Peak shift distribution');
xlabel('nm');

fprintf('\n--- LINE SCAN ---\n');
fprintf('Mean shift: %.2f nm\n', mean(peak_shift_nm));
fprintf('Median shift: %.2f nm\n', median(peak_shift_nm));

%% ================= COLOC vs NON-COLOC =================

L_I1 = bwlabel(m1);
L_I2 = bwlabel(m2);

coloc_mask = logical(tiff3);

coloc_ids_I1 = unique(L_I1(coloc_mask)); coloc_ids_I1(coloc_ids_I1==0) = [];
coloc_ids_I2 = unique(L_I2(coloc_mask)); coloc_ids_I2(coloc_ids_I2==0) = [];

I1_coloc = ismember(L_I1, coloc_ids_I1);
I2_coloc = ismember(L_I2, coloc_ids_I2);

I1_noncoloc = m1 & ~I1_coloc;
I2_noncoloc = m2 & ~I2_coloc;

figure;
subplot(2,2,1); imshow(I1_coloc); title('I1 coloc');
subplot(2,2,2); imshow(I1_noncoloc); title('I1 non-coloc');
subplot(2,2,3); imshow(I2_coloc); title('I2 coloc');
subplot(2,2,4); imshow(I2_noncoloc); title('I2 non-coloc');

%% ================= PIXEL OVERLAP =================

fraction_pixel_overlap = sum(tiff3(:)) / sum(m1(:));
fraction_pixel_overlap_rand = sum(rand_I1(:) & m2(:)) / sum(m1(:));

fprintf('\n--- PIXEL OVERLAP ---\n');
fprintf('Real: %.2f%%\n', fraction_pixel_overlap*100);
fprintf('Random: %.2f%%\n', fraction_pixel_overlap_rand*100);

%% ================= SAVE =================

save('results_int16_full_pipeline.mat');