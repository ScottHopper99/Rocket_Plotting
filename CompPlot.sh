#!/bin/bash
##Compiles the code into an executable snapshot and then automatically submits it to slurm.
# 1. Find the next number (starts at 0 if no RP_ files exist)
last_num=$(ls RP_* 2>/dev/null | grep -oE '[0-9]+' | sort -n | tail -1)
if [ -z "$last_num" ]; then
    next_num=0
else
    next_num=$((last_num + 1))
fi

EXE_NAME="RP_${next_num}"

# 2. Compile the snapshot
echo "Compiling $EXE_NAME..."
module load MATLAB
mcc -m AutoPlot.m -a ./NRKData/ -o "$EXE_NAME"

# 3. Submit to Slurm
sbatch cplt.bat "$EXE_NAME"
echo "Submitted $EXE_NAME to Slurm."
echo "It will be removed automatically when the job is complete."
