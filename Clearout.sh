#!/bin/bash
#Clears all .out files in Rocket_Plotting directory that have arisen from use of slurm.
#To run it, use the command bash Clearout.sh
#Only use if intending to delete all .out files in local directory!
rm -f *.out
echo "All .out files have been erased."