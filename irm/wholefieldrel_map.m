clear
dirname='M:\Upasana\Nikon\Hemifusion\080926\DM\2hr\Hemifusion\Exported\001\Set';
old_dir=cd(dirname)
list=dir('*.tif');
nfiles=length(list);
inmin=500.99567;
conv= 6.81029;

for n=1:1000
     
A1=imread(list(n).name);
A=double(A1);
Im(:,:,n)=double((A-inmin)./conv);
% imshow(A, []);
end
 imstd=std(Im,0,3);
 im_mean=mean(Im,3);
% imshow(im_mean, [2 15]); colormap jet; colorbar
sd_001=imstd;
rel_001=im_mean;
save ('rel_001.mat','rel_001')
save ('sd_001.mat','sd_001')
cd(old_dir)