#!/bin/bash
#SBATCH --account=msml604-class
#SBATCH --partition=debug
#SBATCH --time=00:10:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G
#SBATCH --job-name=debug
#SBATCH --output=/home/rayhanbp/scratch.msml604/logs/%x-%j.out
#SBATCH --error=/home/rayhanbp/scratch.msml604/logs/%x-%j.err

# Debug-partition smoke test. 15-minute hard ceiling on this partition.
# Use this to verify code changes import / start cleanly before submitting
# anything heavier. No GPU on debug nodes.

set -euo pipefail

# Module + venv setup
source /etc/profile
module purge
module load pytorch/2.0.1
source "$HOME/envs/main/bin/activate"

# Match thread caps to allocation
export OMP_NUM_THREADS="${SLURM_CPUS_PER_TASK:-1}"
export MKL_NUM_THREADS="${SLURM_CPUS_PER_TASK:-1}"
export OPENBLAS_NUM_THREADS="${SLURM_CPUS_PER_TASK:-1}"
export NUMEXPR_NUM_THREADS="${SLURM_CPUS_PER_TASK:-1}"

# Where you actually run
cd "$HOME/optimization-project"

echo "Host: $(hostname)"
echo "Job:  $SLURM_JOB_ID"
echo "CPUs: $SLURM_CPUS_PER_TASK"

# Replace with the entrypoint for whatever you're testing
python -u src/main.py "$@"
