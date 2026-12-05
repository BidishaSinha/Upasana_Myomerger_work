clc;
clear;
close all;


%% ============================================================
% SELECT TWO corr_objectwise_all.mat FILES
%% ============================================================

[file,path] = uigetfile(...
    'corr_objectwise_all.mat',...
    'Select corr_objectwise_all files',...
    'MultiSelect','on');


if isequal(file,0)
    error('No files selected')
end


if ischar(file)
    file = {file};
end


%% ============================================================
% LOAD AND COMBINE
%% ============================================================

All_DeltaSD = [];
All_TransitionProb = [];

All_CellID = [];
All_ObjectID = [];


for i = 1:length(file)

    load(fullfile(path,file{i}),...
        'All_DeltaSD',...
        'All_TransitionProb',...
        'All_CellID',...
        'All_ObjectID');


    % temporary storage
    if i==1

        DeltaSD_all = All_DeltaSD;
        Transition_all = All_TransitionProb;

        Cell_all = All_CellID;
        Object_all = All_ObjectID;

    else

        DeltaSD_all = [DeltaSD_all; All_DeltaSD];

        Transition_all = [Transition_all; ...
                          All_TransitionProb];

        Cell_all = [Cell_all; All_CellID];

        Object_all = [Object_all; All_ObjectID];

    end

end



%% ============================================================
% CORRELATION AFTER POOLING OBJECTS
%% ============================================================

CorrCoeff = nan(9,1);
Pvalue = nan(9,1);


for k = 1:9


    valid = ~isnan(DeltaSD_all) & ...
            ~isnan(Transition_all(:,k));


    [CorrCoeff(k),Pvalue(k)] = corr(...
        DeltaSD_all(valid),...
        Transition_all(valid,k),...
        'Type','Spearman');

end



CorrMatrix = reshape(CorrCoeff,3,3);

PMatrix = reshape(Pvalue,3,3);



%% ============================================================
% SAVE COMBINED RESULT
%% ============================================================


save('corr_objectwise_COMBINED.mat',...
    'DeltaSD_all',...
    'Transition_all',...
    'Cell_all',...
    'Object_all',...
    'CorrMatrix',...
    'PMatrix');



%% ============================================================
% DISPLAY HEATMAP
%% ============================================================


StateNames={'Peak','Saddle','Valley'};


figure('Color','w',...
       'Position',[200 200 700 600])


imagesc(CorrMatrix)

axis image

colormap(turbo)

colorbar

caxis([-1 1])


xticks(1:3)
yticks(1:3)

xticklabels(StateNames)
yticklabels(StateNames)


xlabel('Transition TO')
ylabel('Transition FROM')


title('Combined Object-wise \DeltaSD vs Transition Probability')



for i=1:3
    for j=1:3

        text(j,i,...
            sprintf('r=%.2f\np=%.3g',...
            CorrMatrix(i,j),...
            PMatrix(i,j)),...
            'HorizontalAlignment','center',...
            'FontWeight','bold',...
            'Color','w');

    end
end


saveas(gcf,'corr_objectwise_COMBINED.png')


