#!/bin/bash
#Runs plotting routine locally in terminal as opposed to submitting a serial job to slurm
#To run it, use the command ./locplt
module load MATLAB
matlab -singleCompThread -nodisplay -nosplash -r AutoPlot