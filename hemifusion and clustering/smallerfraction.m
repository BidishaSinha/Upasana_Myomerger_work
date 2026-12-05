clear;clc;close all;

%% load a results .mat file saved by contact_tile_rois.m
[f, p] = uigetfile('*.mat', 'Select results .mat file');
if isequal(f, 0), return; end
S = load(fullfile(p, f));

%% enter the equivalent-diameter threshold
eqd_thresh = input('Equivalent diameter threshold (um), e.g. 0.15 for 150 nm: ');

%% per-object values (recomputed from the saved label image)
pixel_size = S.pixel_size;                 % um
tile       = S.tile;                       % ROI side in px
tiles      = S.tiles;                      % [row col] top-left of each ROI
nROI       = size(tiles,1);

obj    = regionprops(S.BW1, 'Centroid', 'EquivDiameter', 'Area');
if isempty(obj)
    error('No objects in this file.');
end
cen    = reshape([obj.Centroid], 2, []).';           % [x y]
eqd    = [obj.EquivDiameter].' * pixel_size;         % um
area   = [obj.Area].' * pixel_size^2;                % um^2
isSmall = eqd < eqd_thresh;

%% fraction of small clusters in each ROI
ROI_id               = (1:nROI).';
N_objects            = zeros(nROI,1);
N_small              = zeros(nROI,1);
Fraction_small       = nan(nROI,1);   % small objects / all objects (by number)
Area_fraction_small  = nan(nROI,1);   % area of small objects / area of all objects
Small_density        = zeros(nROI,1); % small objects per um^2

tile_area_um2 = (tile*pixel_size)^2;

for k = 1 : nROI
    r = tiles(k,1); c = tiles(k,2);
    inTile = cen(:,1) >= c-0.5 & cen(:,1) < c+tile-0.5 & ...
             cen(:,2) >= r-0.5 & cen(:,2) < r+tile-0.5;

    N_objects(k)     = nnz(inTile);
    N_small(k)       = nnz(inTile & isSmall);
    Small_density(k) = N_small(k) / tile_area_um2;
    if N_objects(k) > 0
        Fraction_small(k)      = N_small(k) / N_objects(k);
        Area_fraction_small(k) = sum(area(inTile & isSmall)) / sum(area(inTile));
    end
end

Small_results = table(ROI_id, N_objects, N_small, Fraction_small, ...
                      Area_fraction_small, Small_density);
disp(Small_results)

mean_Fraction_small   = mean(Fraction_small, 'omitnan');
sd_Fraction_small     = std(Fraction_small, 'omitnan');
median_Fraction_small = median(Fraction_small, 'omitnan');
fprintf('Threshold %.3f um: mean fraction of small clusters = %.3f +/- %.3f (n = %d ROIs)\n', ...
        eqd_thresh, mean_Fraction_small, sd_Fraction_small, nROI);

%% plots
figure;
bar(ROI_id, Fraction_small, 'FaceColor', 'm');
xlabel('ROI'); ylabel('Fraction of small clusters');
title(sprintf('Equivalent diameter < %.0f nm', eqd_thresh*1000));
ylim([0 1]);

figure;
histogram(eqd, 'FaceColor', 'g'); hold on;   % all objects inside the mask
xline(eqd_thresh, 'm', 'LineWidth', 1.5);
xlabel('Equivalent diameter (\mum)'); ylabel('Count');
legend('All objects', 'Threshold');
hold off;

%% save
[~, base] = fileparts(f);
tag = sprintf('_small_%03dnm', round(eqd_thresh*1000));
save(fullfile(p, [base tag '.mat']), 'Small_results', 'eqd_thresh', ...
     'mean_Fraction_small', 'sd_Fraction_small', 'median_Fraction_small');
writetable(Small_results, fullfile(p, [base tag '.csv']));