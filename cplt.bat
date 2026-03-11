#!/bin/bash
##Submits a compiled version of the code to slurm. Make sure to run bash make.sh to compile the code first, and that will run this automatically.
#SBATCH --account=rockhpc_pbcdasi		#Project
#SBATCH --partition=default_free		#Partition (leave commented out to use default partition)
#SBATCH --job-name=Plot        # create a short name for your job
#SBATCH --nodes=1                # node count
#SBATCH --ntasks=1               # total number of tasks across all nodes
#SBATCH --cpus-per-task=1        # cpu-cores per task (>1 if multi-threaded tasks)
#SBATCH --mem-per-cpu=8G         # memory per cpu-core (4G per cpu-core is default)
#SBATCH --time=00:60:00          # total run time limit (HH:MM:SS)
./$1

rm "$1" ##Removes executable when done.