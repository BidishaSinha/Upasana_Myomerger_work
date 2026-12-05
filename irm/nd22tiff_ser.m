%%
path = "E:\Upasana BS lab\06.01.23\simva5um\";
f = fullfile(path, "*.nd2");
list = dir(f);
%%
for jj = 1:length(list)
    clearvars -except path f list jj
    dirname = list(jj).name(1:end-4);
    path11 = strcat("E:\Upasana BS lab\06.01.23\simva5um\Exported\", dirname);
    mkdir(path11);
    cd (path11);
    mkdir("set")
    cd("set")
    path22 = strcat(path , list(jj).name);
    aa = convertStringsToChars(path22);
    img = bfopen(aa);
    bb = img{1,1};
    for ii = 1:length(bb)
        name = strcat('001', sprintf('%04d',ii), '.tif');
        %im_c(:,:,ii) = bb{ii,1};
        imwrite(bb{ii,1},name)
    end
    cd (path);
end
        %%
% for i = 1:size(im_c,3);
%     imshow(im_c(:,:,i),[])
%     %pause(.001);
% end