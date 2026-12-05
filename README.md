[Master README.md](https://github.com/user-attachments/files/35910641/Master.README.md)
# Repository-name
All codes related to the manuscript

______________
1. Coloc

areafrac_STED_new_v1 (main code)
 Input needed : load the image
                draw cell boundary
                threshold value, size filter (ThreshA, ThreshB)
                pixel size

______________
2. FlipTR

Lifetime_analysis_roiwise_Upasana (main code)
 Input needed : load intensity and lifetime ".ome.tiff" images
                draw rectangular box around the cell
                threshold value
                intensity threshold (Ithresh, IthreshB)

______________
3. Coloc

coloc_v1 (main code)
 Input needed : load the images of both channels
                draw cell boundary
                threshold value, size filter (ThreshA, ThreshB, ThreshI)
                pixel size
                distance threshold

______________
4. FLIM-STED

1.Base_linescans_withlifetime (main code)
 Input needed : file path where STED, fluorescence and lifetime images are saved
                cell number
                click object centers
                linescan length and width
                pixel size
2.ginputWhite (function file)
3.gaussFWHM_local (function file)

______________
5. IRM

1.nd22tiff_ser (main code)
 Input needed : path of the folder where the ".nd2" files are saved
2.bfmatlab (folder of function files)

wholefieldSDmap, wholefieldrel_map (main code)
 Input needed : file path where 2048 IRM frames are saved
                Imin, conversion factor
                Put scale value for colour map

1.CalculatingPSDwithMaskinparts (main code)
 Input needed : file path where 2048 IRM frames are saved
                draw cell boundary, background
                Conversion factor
                Frame rate
2.psdIMcovMaskpixelreadJG1024Long (function file)

1.Multifol_findFBRnew (main code)
 Input needed : file path where 2048 IRM frames are saved
                No of cells to be analysed
                Draw a rectangular box around a particular cell, cell boundary, nucleus
                Conversion factor, Imin
                FBR size
                Frame rate
2.fitPSD (function file)
3.psdsimfunc6 (function file)

concat_param, sd_mean_tension, plot_FBRwisetension_colate_matrix_grey (main code)
 Input needed : load "BAAAna" files generated from "Multifol_findFBRnew"

FBR Size : M=12;N=12;
Frame rate : 20

______________
6. Curvature analysis

MATLAB code for curvature of objects (Peak, Saddle, Valley)

1.FindEither_FitPoly_compile_v4_all_compile (main code)
 Input needed : file path where image, "rel_" and "sd_" files are saved
                cell number
                click objects
                pixel size
2.ginputWhite (function file)


MATLAB code for curvature of random locations

FindEither_FitPoly_compile_v4_all_compile_bck (main code)
 Input needed : file path where image, "rel_" and "sd_" files are saved
                cell number
                click locations
                pixel size


MATLAB code for 5x5 fitted patch visualisation

FindEither_FitPoly_compile_v4_all_compile_with5x5 (main code)
 Input needed : file path where image, "rel_" and "sd_" files are saved
                cell number
                run after "FindEither_FitPoly_compile_v4_all_compile"


MATLAB code for curvature with time

allframes_curvature_v6 (main code)
 Input needed : file path where image and IRM time series are saved
                cell number
                Imin, conversion factor
                No of frames to average
                click objects
                pixel size

allframes_curvature_v6_bck (main code, random locations)
 Input needed : file path where image and IRM time series are saved
                cell number
                Imin, conversion factor
                No of frames to average
                click locations
                pixel size


MATLAB code for transition probability

pdfoftransition_v7 (main code)
 Input needed : select folder of "CurvatureTimeSeries" files
                R2 threshold
                No of random shuffles


MATLAB code for flip frequency

flipping_frquency_1 (main code)
 Input needed : "CurvatureTimeSeries_bck" files in the current folder


MATLAB code for class dependent flips

class_dependent_flip_analysis (main code)
 Input needed : enter REAL or RANDOM
                load "CurvatureTimeSeries" files


MATLAB code for flips vs SD

flipvsSDcolate (main code)
 Input needed : load flip ".mat" files

flipvsSDcolate_classwise (main code)
 Input needed : load two class-wise flip ".mat" files


MATLAB code for transition probability vs SD

Transition_SD_objectwise_corr_colate (main code)
 Input needed : load "corr_objectwise_all.mat" files


pixel size : 65 nm
Fitting patch : 5x5
R2 threshold : 0.7
No of frames averaged : 50

______________
7. Hemifusion and STED analysis

areafrac_new_modified_STED (main code)
 Input needed : load the image
                draw cell boundary
                threshold value, size filter (ThreshA, ThreshB)
                intensity threshold (ThreshI)
                pixel size
                path of the folder where results will be saved

smallerfraction (main code)
 Input needed : load results ".mat" file generated from "contact_tile_rois"
                equivalent diameter threshold

______________
8. PSF broadening simulation

PSF_broadened_v5 (main code)
 Input needed : pixel size
                PSF FWHM
                range of object radius (min_rad, max_rad, rad_interval)
