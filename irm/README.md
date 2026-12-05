# Repository-name
All codes related to the manuscript

______________
MATLAB code for converting .nd2 files to .tif images

1.nd22tiff_ser (main code)
 Input needed : path of the folder where the ".nd2" files are saved
2.bfmatlab (folder of function files)

______________
MATLAB code for generating temporal map

wholefieldSDmap (main code)
 Input needed : file path where 2048 IRM frames are saved
                Imin, conversion factor
                Put scale value for colour map

______________
MATLAB code for generating relative height map

wholefieldrel_map (main code)
 Input needed : file path where IRM frames are saved
                Imin, conversion factor

______________
MATLAB code for calculation of PCOV

1.CalculatingPSDwithMaskinparts (main code)
 Input needed : file path where 2048 IRM frames are saved
                No of cells to be analyzed in one frame
                draw cell boundary, background
                Conversion factor
                Frame rate
2.psdIMcovMaskpixelreadJG1024Long (function file)

______________
MATLAB code for calculation of temporal, spatial fluctuation, tension, active temp,
cytoplasmic viscosity, Confinement of all FBRs

1.Multifol_findFBRnew (main code)
 Input needed : file path where 2048 IRM frames are saved
                No of cells to be analysed
                Draw a rectangular box around a particular cell to be analyzed
                draw cell boundary, nucleus
                Conversion factor
                Imin
                FBR size
                Frame rate
2.fitPSD (function file)
3.psdsimfunc6 (function file)

______________
MATLAB code for collating parameters of all cells

concat_param (main code)
 Input needed : load "BAAAna" files generated from "Multifol_findFBRnew"

______________
MATLAB code for mean, SD and heterogeneity of tension

sd_mean_tension (main code)
 Input needed : load "BAAAna" files generated from "Multifol_findFBRnew"

______________
MATLAB code for Tension Mapping FBR wise

plot_FBRwisetension_colate_matrix_grey (main code)
 Input needed : load "BAAAna" files generated from "Multifol_findFBRnew"
                fbr size
                scale value for colour map

______________

FBR Size : M=12;N=12;
Frame rate : 20
