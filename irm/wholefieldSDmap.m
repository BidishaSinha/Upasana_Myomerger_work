clear
dirname='J:\Upasana\Nikon\100624\control\dish1\Exported\001\Set';
old_dir=cd(dirname)
list=dir('*.tif');
nfiles=length(list);
inmin=521.50005;conv=8.95122;

for n=1:2048
     
A1=imread(list(n).name);
A=double(A1);
Im(:,:,n)=double((A-inmin)./conv);
% imshow(A, []);
end
imstd=std(Im,0,3);
imshow(imstd, [2 15]); colormap jet; colorbar
cd(old_dir)