clear;
clc;
close all;


%% ===================== Constants =======================================

gd_pix = 1;

pix_size = 20;       % <<< CHANGE THIS (20, 80, etc.)

scale_factor = pix_size/gd_pix;


% PSF

psf_FWHM = 200;

FWHM_prefac = 2*sqrt(2*log(2));

psf_sig_pix = psf_FWHM/FWHM_prefac/gd_pix;



% Object size

min_rad = 2;

max_rad = 250;

rad_interval = 10;


rads = min_rad:rad_interval:(max_rad-rad_interval);


diameter_estimates=zeros(size(rads));



%% ===================== Main calculation ================================

for i = 1:length(rads)


    r=rads(i);


    %% -------- Grid -----------------------------------------------------

    xy_lim=max(round(10*r),round(10*psf_sig_pix));


    xy_lim=floor(xy_lim/scale_factor)*scale_factor;


    x=0:xy_lim-1;

    y=x;


    x0=floor(length(x)/2);

    y0=x0;



    %% -------- PSF ------------------------------------------------------

    psf=Gaussian2D(x,y,...
                   psf_sig_pix,...
                   x0,y0,...
                   1,0);


    psf=psf/sum(psf(:));



    %% -------- Object ---------------------------------------------------

    obj=topHat2D(x,y,x0,y0,r);



    %% -------- Optical convolution --------------------------------------

    blurred=conv2(obj,psf,'same');



    %% -------- Detector pixel integration -------------------------------

    if scale_factor>1


        Nx=xy_lim/scale_factor;


        temp=reshape(blurred,...
                     scale_factor,...
                     Nx,...
                     scale_factor,...
                     Nx);


        img=squeeze(mean(mean(temp,1),3));


        img=img.';


    else

        img=blurred;

    end



    %% -------- Normalize ------------------------------------------------

    img=img-min(img(:));

    img=img/max(img(:));



    %% -------- Smooth radial profile ------------------------------------

    [Ny,Nx]=size(img);


    cx=(Nx+1)/2;

    cy=(Ny+1)/2;


    [xx,yy]=meshgrid(1:Nx,1:Ny);


    R=sqrt((xx-cx).^2+(yy-cy).^2);



    % sub pixel radial sampling

    dr=0.05;          % detector pixels

    r_bins=0:dr:max(R(:));


    radial=zeros(size(r_bins));


    for k=1:length(r_bins)-1


        mask=(R>=r_bins(k)) & ...
             (R<r_bins(k+1));


        if any(mask(:))

            radial(k)=mean(img(mask));

        else

            radial(k)=NaN;

        end

    end



    radial=radial(1:end-1);

    r_bins=r_bins(1:end-1);



    % remove empty points

    valid=~isnan(radial);

    radial=radial(valid);

    r_bins=r_bins(valid);



    % normalize

    radial=(radial-min(radial))/...
           (max(radial)-min(radial));



    %% -------- Erf edge fitting -----------------------------------------

    % edge model

    edge_fun=@(p,r) ...
        p(1)+p(2)*0.5*erfc((r-p(3))/p(4));



    % Initial guesses

    p0=[0 1 r/scale_factor 2];


    options=optimset('Display','off');


    try


        p=lsqcurvefit(edge_fun,...
                      p0,...
                      r_bins,...
                      radial,...
                      [],[],...
                      options);



        r_edge=p(3);



        diameter_estimates(i)=...
            2*r_edge*pix_size;


    catch


        diameter_estimates(i)=NaN;


    end


end



%% ===================== Plot ============================================

figure;


plot(2*rads,...
     diameter_estimates,...
     'o-',...
     'MarkerSize',6,...
     'LineWidth',1.5);


grid on;


xlabel('Original object diameter (nm)');


ylabel('Measured diameter (nm)');


title(['Smooth erf edge fitting, Pixel size = ',...
       num2str(pix_size),' nm']);



%% ===================== Example image ==================================

r=40;


xy_lim=max(round(10*r),round(10*psf_sig_pix));


xy_lim=floor(xy_lim/scale_factor)*scale_factor;


x=0:xy_lim-1;

y=x;


x0=floor(length(x)/2);

y0=x0;



psf=Gaussian2D(x,y,...
               psf_sig_pix,...
               x0,y0,...
               1,0);


psf=psf/sum(psf(:));



obj=topHat2D(x,y,x0,y0,r);



blurred=conv2(obj,psf,'same');



if scale_factor>1


    Nx=xy_lim/scale_factor;


    temp=reshape(blurred,...
                 scale_factor,...
                 Nx,...
                 scale_factor,...
                 Nx);


    detector=squeeze(mean(mean(temp,1),3));


    detector=detector.';


else

    detector=blurred;

end



figure;

imshow(obj,[]);

title('Original object');



figure;

imshow(blurred,[]);

title('After PSF convolution');



figure;

imshow(detector,[]);

title(['Detector image, pixel size = ',...
       num2str(pix_size),' nm']);



%% ===================== Functions =======================================


function y=Gaussian1D(x,sig,x0,A,c)

y=A*(1/(sqrt(2*pi)*sig))*...
    exp(-(x-x0).^2/(2*sig^2))+c;

end



function g=Gaussian2D(x,y,sig,x0,y0,A,c)

gx=Gaussian1D(x,sig,x0,A,c);

gy=Gaussian1D(y,sig,y0,A,c);

g=gy.'*gx;

end



function obj=topHat2D(x,y,x0,y0,r)

[X,Y]=meshgrid(x,y);

R=sqrt((X-x0).^2+(Y-y0).^2);

obj=zeros(size(R));

obj(R<=r)=1;

end
