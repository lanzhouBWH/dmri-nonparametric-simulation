#!/usr/bin/env bash

#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem-per-cpu=32G
#SBATCH -t 00:30:00
#SBATCH --partition debug
#SBATCH --array=1-250
#SBATCH --output=ooo/p5-%j-%a.out
#SBATCH --error=ooo/p5-%j-%a.err

echo '-------------------------------'
cd ${SLURM_SUBMIT_DIR}
echo ${SLURM_SUBMIT_DIR}
echo Running on host $(hostname)
echo Time is $(date)
echo SLURM_NODES are $(echo ${SLURM_NODELIST})
echo '-------------------------------'
echo -e '\n\n'

export TOTALPROCS=${SLURM_CPUS_ON_NODE}


module load R/4.4.0
R --slave -f Protocol_5.R

module load miniconda3
python3 PROTOCOL_5_S93.py

