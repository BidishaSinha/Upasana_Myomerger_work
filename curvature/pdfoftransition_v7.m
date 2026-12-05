clc;
clear;
close all;

%% ============================================================
% PARAMETERS
%% ============================================================

R2threshold = 0.7;
nRandom = 200;

stateNames = {'Peak','Saddle','Valley'};

%% ============================================================
% SELECT FOLDER
%% ============================================================

folder = uigetdir(pwd,'Select MAT folder');
files = dir(fullfile(folder,'*.mat'));

%% ============================================================
% STORAGE
%% ============================================================

all_k1 = [];
all_k2 = [];
all_occ = []; 
%% ============================================================
% LOAD DATA
%% ============================================================

for f = 1:numel(files)

    S = load(fullfile(files(f).folder,files(f).name));

    if ~isfield(S,'objCurvature'); continue; end

    for o = 1:numel(S.objCurvature)

        C = S.objCurvature{o};
        if isempty(C); continue; end

        k1 = C(:,4);
        k2 = C(:,5);
        R2 = C(:,6);

        valid = R2 >= R2threshold;

        k1 = k1(valid);
        k2 = k2(valid);

        if length(k1) < 2; continue; end

        all_k1 = [all_k1; k1];
        all_k2 = [all_k2; k2];
    
    
       
% CELL-WISE STATE

state_cell = zeros(size(k1));

for i = 1:length(k1)

    if k1(i) < 0 && k2(i) < 0
        state_cell(i) = 1;   % Peak

    elseif k1(i) > 0 && k2(i) > 0
        state_cell(i) = 3;   % Valley

    else
        state_cell(i) = 2;   % Saddle
    end
end


% CELL-WISE OCCUPANCY

occ_cell = accumarray(state_cell, 1, [3 1]);
occ_cell = occ_cell / sum(occ_cell);

% store as row
all_occ = [all_occ; occ_cell'];
    end
end

%% ============================================================
% STATE DEFINITION 
%% ============================================================

state = zeros(size(all_k1));

for i = 1:length(state)

    if all_k1(i) < 0 && all_k2(i) < 0
        state(i) = 1;   % Peak

    elseif all_k1(i) > 0 && all_k2(i) > 0
        state(i) = 3;   % Valley

    else
        state(i) = 2;   % Saddle
    end
end

%% ============================================================
% OBSERVED TRANSITIONS
%% ============================================================

Tobs = zeros(3,3);

for t = 1:length(state)-1
    a = state(t);
    b = state(t+1);
    Tobs(a,b) = Tobs(a,b) + 1;
end

Pobs = Tobs ./ (sum(Tobs,2) + eps);

%% ============================================================
% RANDOM MODEL 
%% ============================================================

Trand = zeros(3,3,nRandom);

for r = 1:nRandom

    % block shuffle surrogate (preserves distribution, breaks time order)
    state_rand = state;

    blockSize = 5;
    nBlocks = floor(length(state)/blockSize);

    if nBlocks > 1
        blocks = reshape(state(1:nBlocks*blockSize), blockSize, []);
        blocks = blocks(:, randperm(nBlocks));
        state_rand(1:nBlocks*blockSize) = blocks(:);
    end

    % transition matrix
    for t = 1:length(state_rand)-1
        a = state_rand(t);
        b = state_rand(t+1);
        Trand(a,b,r) = Trand(a,b,r) + 1;
    end
end

TTrand = mean(Trand,3);

Prand_all_prob = zeros(3,3,nRandom);

for r = 1:nRandom

    Tr = Trand(:,:,r);

    % normalize each surrogate transition matrix
    Pr = Tr ./ (sum(Tr,2) + eps);

    Prand_all_prob(:,:,r) = Pr;

end

% mean random probability matrix
Prand = mean(Prand_all_prob,3);

% variability across surrogates (useful later)
Prand_std = std(Prand_all_prob,0,3);
%% ============================================================
% DIFFERENCE MAP
%% ============================================================

% Tdiff = Tobs - TTrand;
 Tdiff = Pobs - Prand;
%% ============================================================
% ENRICHMENT
%% ============================================================

Enrichment = Pobs ./ (Prand ./ (sum(Prand,2)+eps) + eps);

%% ============================================================
% P-VALUE (EMPIRICAL)
%% ============================================================

pValue = zeros(3,3);

for i = 1:3
    for j = 1:3
        randSamples = squeeze(Trand(i,j,:));
        obsValue = Tobs(i,j);

        pValue(i,j) = (sum(randSamples >= obsValue) + 1) / (nRandom + 1);
    end
end

%% ============================================================
% OCCUPANCY
%% ============================================================
% 
occ = accumarray(state,1,[3 1]);
occ = occ / sum(occ);

%% ============================================================
% SAVE
%% ============================================================

save(fullfile(folder,'Final_Markov_Result.mat'),...
    'Tobs','Pobs','Trand','Prand','Tdiff',...
    'Enrichment','pValue','occ','all_k1','all_k2');

%% ============================================================
% FIGURE 1 - OBSERVED
%% ============================================================

figure('Color','w');
imagesc(Pobs);
xticks(1:3);
yticks(1:3);

xticklabels({'Peak','Saddle','Valley'});
yticklabels({'Peak','Saddle','Valley'});

axis square;
colormap(turbo); colorbar;
title('Observed Transition Probability');
xticklabels(stateNames); yticklabels(stateNames);

for i=1:3
    for j=1:3
        text(j,i,sprintf('%.2f',Pobs(i,j)),...
            'HorizontalAlignment','center','Color','w');
    end
end
saveas(gcf,fullfile(folder,'Observed.png'));
%% ============================================================
% FIGURE 2 - RANDOM
%% ============================================================

figure('Color','w');
imagesc(Prand);
xticks(1:3);
yticks(1:3);

xticklabels({'Peak','Saddle','Valley'});
yticklabels({'Peak','Saddle','Valley'});

axis square;
colormap(turbo); colorbar;
title('Random Transition Probability');

for i=1:3
    for j=1:3
        text(j,i,sprintf('%.2f',Prand(i,j)),...
            'HorizontalAlignment','center','Color','w');
    end
end
saveas(gcf,fullfile(folder,'Random.png'));
%% ============================================================
% FIGURE 3 - ENRICHMENT
%% ============================================================

figure('Color','w');
imagesc(Enrichment);
xticks(1:3);
yticks(1:3);

xticklabels({'Peak','Saddle','Valley'});
yticklabels({'Peak','Saddle','Valley'});

axis square;
colormap(turbo); colorbar;
title('Enrichment (Obs / Random)');

for i=1:3
    for j=1:3
        text(j,i,sprintf('%.2f',Enrichment(i,j)),...
            'HorizontalAlignment','center');
    end
end
saveas(gcf,fullfile(folder,'Enrichment.png'));

%% ============================================================
% FIGURE 4 - DIFFERENCE
%% ============================================================

figure('Color','w');
imagesc(Tdiff);
xticks(1:3);
yticks(1:3);

xticklabels({'Peak','Saddle','Valley'});
yticklabels({'Peak','Saddle','Valley'});

axis square;
colormap(turbo); colorbar;
title('Difference (Obs - Random)');

for i=1:3
    for j=1:3
        text(j,i,sprintf('%.2f',Tdiff(i,j)),...
            'HorizontalAlignment','center');
    end
end
saveas(gcf,fullfile(folder,'Transition_Difference.png'));
%% ============================================================
% FIGURE 5 - NETWORK (SELF INCLUDED)
%% ============================================================

figure('Color','w'); hold on;

G = digraph(Pobs, stateNames);

p = plot(G,'Layout','circle');

p.LineWidth = 1 + 8*G.Edges.Weight;
p.EdgeCData = G.Edges.Weight;

colormap(turbo);
colorbar;

title('Transition Network');

for e = 1:numedges(G)

    s = G.Edges.EndNodes{e,1};
    t = G.Edges.EndNodes{e,2};

    text((p.XData(find(strcmp(stateNames,s))) + ...
          p.XData(find(strcmp(stateNames,t))))/2, ...
         (p.YData(find(strcmp(stateNames,s))) + ...
          p.YData(find(strcmp(stateNames,t))))/2, ...
         sprintf('%.2f',G.Edges.Weight(e)),...
         'FontWeight','bold');
end

saveas(gcf,fullfile(folder,'Network.png'));
%% ============================================================
% FIGURE 6 - OCCUPANCY
% %% ============================================================
% 
% figure('Color','w');
% bar(occ,'FaceColor',[0.2 0.6 0.8]);
% xticklabels(stateNames);
% ylabel('Fraction');
% 
% for i=1:3
%     text(i,occ(i),sprintf('%.2f',occ(i)),...
%         'HorizontalAlignment','center');
% end
% title('State Occupancy');
% saveas(gcf,fullfile(folder,'StateOccupancy.png'));
%% FIGURE 6 - OCCUPANCY (BOXPLOT ACROSS CELLS)

figure('Color','w');

boxplot(all_occ, 'Labels', stateNames);

ylabel('Fraction');
title('State Occupancy Across Cells');

grid on;
saveas(gcf,fullfile(folder,'StateOccupancy_Boxplot.png'));
%% STATISTICS - MANN WHITNEY U TEST

[p12, h12] = ranksum(all_occ(:,1), all_occ(:,2)); % Peak vs Saddle
[p13, h13] = ranksum(all_occ(:,1), all_occ(:,3)); % Peak vs Valley
[p23, h23] = ranksum(all_occ(:,2), all_occ(:,3)); % Saddle vs Valley

fprintf('\nMann-Whitney U Tests:\n');
fprintf('Peak vs Saddle  p = %.4f\n', p12);
fprintf('Peak vs Valley   p = %.4f\n', p13);
fprintf('Saddle vs Valley p = %.4f\n', p23);
%% ============================================================
% FIGURE 7 - P-VALUE
%% ============================================================

figure('Color','w');
imagesc(pValue);
xticks(1:3);
yticks(1:3);

xticklabels({'Peak','Saddle','Valley'});
yticklabels({'Peak','Saddle','Valley'});

axis square;
colormap(turbo); colorbar;
title('Empirical p-value');

for i=1:3
    for j=1:3
        text(j,i,sprintf('%.3f',pValue(i,j)),...
            'HorizontalAlignment','center','Color','w');
    end
end
saveas(gcf,fullfile(folder,'pValue.png'));
%% ============================================================
% FIGURE 8 - NETWORK 


figure('Color','w');

G = digraph(Pobs, stateNames);

p = plot(G,'Layout','circle','NodeLabel',{});

p.ArrowSize = 15;

p.LineWidth = 1 + 10 * G.Edges.Weight;



stateNames = {'Peak','Saddle','Valley'};

for k = 1:3
    text(p.XData(k), p.YData(k), ...
        stateNames{k}, ...
        'FontWeight','bold', ...
        'FontSize',14, ...
        'HorizontalAlignment','center', ...
        'VerticalAlignment','middle');
end

alphaSig = 0.05;

E = Enrichment;
logE = log2(E + eps);

% default gray for non-significant edges
edgeColors = repmat([0.7 0.7 0.7], numedges(G), 1);

sigMask = false(size(E));

for i = 1:3
    for j = 1:3
        if pValue(i,j) < alphaSig
            sigMask(i,j) = true;
        end
    end
end

% color only significant edges
if any(sigMask(:))

    vals = logE(sigMask);
    vmin = min(vals);
    vmax = max(vals);

    if vmin == vmax
        vmax = vmin + 1;
    end

    cmap = turbo(256);

    for e = 1:numedges(G)

        s = find(strcmp(stateNames, G.Edges.EndNodes{e,1}));
        t = find(strcmp(stateNames, G.Edges.EndNodes{e,2}));

        if sigMask(s,t)

            v = logE(s,t);

            idx = round(1 + 255*(v - vmin)/(vmax - vmin));
            idx = max(1,min(256,idx));

            edgeColors(e,:) = cmap(idx,:);
        end

    end
end

p.EdgeColor = edgeColors;



for e = 1:numedges(G)

    s = G.Edges.EndNodes{e,1};
    t = G.Edges.EndNodes{e,2};

    si = find(strcmp(stateNames,s));
    ti = find(strcmp(stateNames,t));

    x = (p.XData(si) + p.XData(ti))/2;
    y = (p.YData(si) + p.YData(ti))/2;

    text(x,y,...
        sprintf('%.2f',G.Edges.Weight(e)),...
        'FontWeight','bold',...
        'HorizontalAlignment','center',...
        'BackgroundColor','w');
end



colormap(turbo);
cb = colorbar;
cb.Label.String = 'log2(Enrichment) (significant only)';

title('Transition Network (Width = Pobs, Color = Enrichment)');
saveas(gcf,fullfile(folder,'Transition Network.png'));