function fwhm_val = gaussFWHM_local(line, pixelSize)
    % line: symmetric 1D profile (2*l+1 pixels)
    % pixelSize: nm/pixel
    % Fit Gaussian only to 5 pixels around center
    line = double(line);
    line = line - min(line);      % baseline correction
    
    len = numel(line);
    centerIdx = ceil(len/2);      % center pixel
    
    % Define 5-pixel window: 2 left + center + 2 right
    idxStart = max(centerIdx-2,1);
    idxEnd   = min(centerIdx+2,len);
    
    x = idxStart:idxEnd;
    y = line(x);
    
    % If all values zero, return NaN
    if max(y) == 0
        fwhm_val = NaN;
        return
    end
    
    % Initial guess: amplitude, center, sigma
    amp0 = max(y);
    cen0 = ceil(numel(y)/2);
    sigma0 = 1;  % 1 pixel for narrow peak
    
    % Gaussian model
    gaussEqn = @(p,x) p(1)*exp(-(x-p(2)).^2/(2*p(3)^2));
    
    % Fit using lsqcurvefit
    opts = optimset('Display','off');
    try
        pFit = lsqcurvefit(gaussEqn, [amp0, cen0, sigma0], 1:numel(y), y, [], [], opts);
        sigma = pFit(3);
        fwhm_val = 2*sqrt(2*log(2)) * sigma * pixelSize;  % FWHM in nm
    catch
        fwhm_val = NaN;  % fit failed
    end
end
