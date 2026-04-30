#!/bin/bash
#Runs plotting routine locally in terminal as opposed to submitting a serial job to slurm
#To run it, use the command bash locplt.sh
##module load MATLAB
module load MATLAB/2024a
matlab -singleCompThread -nodisplay -nosplash -r AutoPlot