Allfilenames=uigetfile({'*.mat'},'Select all matfiles to work woth','MultiSelect','On');
[rr ncells]=size(Allfilenames);loadten='n';
sd_ten_c=[];Ten_mean_c=[]; s=[];h=[];
%%
for nn=1:ncells 
 clearvars -except sd_ten_c Ten_mean_c Allfilenames rr ncells nn s h
 name=Allfilenames{nn};filename = name
 load(filename);
 sd_ten_c=[sd_ten_c;std(fbrTen(:,2))];
 Ten_mean_c = [Ten_mean_c; mean(fbrTen(:,2))];
 s= std(fbrTen(:,2))./mean(fbrTen(:,2));
 h = [h;s];
end
%%
save('nf_2_h.mat','sd_ten_c','Ten_mean_c','h')