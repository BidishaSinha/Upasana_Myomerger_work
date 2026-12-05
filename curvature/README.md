# Repository-name
All codes related to the manuscript

______________
MATLAB code for curvature of objects (Peak, Saddle, Valley)

1.FindEither_FitPoly_compile_v4_all_compile (main code)
 Input needed : file path where image, "rel_" and "sd_" files are saved
                cell number
                click objects
                pixel size
2.ginputWhite (function file)

______________
MATLAB code for curvature of random locations

FindEither_FitPoly_compile_v4_all_compile_bck (main code)
 Input needed : file path where image, "rel_" and "sd_" files are saved
                cell number
                click locations
                pixel size

______________
MATLAB code for 5x5 fitted patch visualisation

FindEither_FitPoly_compile_v4_all_compile_with5x5 (main code)
 Input needed : file path where image, "rel_" and "sd_" files are saved
                cell number
                run after "FindEither_FitPoly_compile_v4_all_compile"

______________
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

______________
MATLAB code for transition probability

pdfoftransition_v7 (main code)
 Input needed : select folder of "CurvatureTimeSeries" files
                R2 threshold
                No of random shuffles

______________
MATLAB code for flip frequency

flipping_frquency_1 (main code)
 Input needed : "CurvatureTimeSeries_bck" files in the current folder

______________
MATLAB code for class dependent flips

class_dependent_flip_analysis (main code)
 Input needed : enter REAL or RANDOM
                load "CurvatureTimeSeries" files

______________
MATLAB code for flips vs SD

flipvsSDcolate (main code)
 Input needed : load flip ".mat" files

flipvsSDcolate_classwise (main code)
 Input needed : load two class-wise flip ".mat" files

______________
MATLAB code for transition probability vs SD

Transition_SD_objectwise_corr_colate (main code)
 Input needed : load "corr_objectwise_all.mat" files

______________

pixel size : 65 nm
Fitting patch : 5x5
R2 threshold : 0.7
No of frames averaged : 50
