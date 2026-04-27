#!/bin/bash
#SBATCH --account=msml604-class
#SBATCH --partition=gpu-a100
#SBATCH --qos=scavenger
#SBATCH --time=08:00:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH --gres=gpu:a100:1
#SBATCH --requeue
#SBATCH --signal=B:USR1@120
#SBATCH --job-name=gpu-job
#SBATCH --output=/home/rayhanbp/scratch.msml604/logs/%x-%j.out
#SBATCH --error=/home/rayhanbp/scratch.msml604/logs/%x-%j.err

# Free GPU job: 1× A100 under scavenger QoS (UsageFactor 0.0 — bills 0 kSU).
# Preemptible: a higher-priority job can kill this and Slurm will requeue it.
# Always implement checkpointing for runs longer than ~15 min — see USR1 trap.
#
# To switch to H100, change the partition to `gpu-h100`, the gres to
# `gpu:h100:1`, and add `--constraint=icelake` if you want to tune compile
# flags to the host. H100s are billed 144x CPU under `normal` (3x A100), but
# free under scavenger like everything else.

set -euo pipefail

trap 'echo "[$(date)] Got USR1 — checkpointing for requeue"; touch checkpoint.requeued; exit 0' USR1

source /etc/profile
module purge
module load pytorch/2.0.1
source "$HOME/envs/main/bin/activate"

export OMP_NUM_THREADS="${SLURM_CPUS_PER_TASK:-1}"
export MKL_NUM_THREADS="${SLURM_CPUS_PER_TASK:-1}"
export OPENBLAS_NUM_THREADS="${SLURM_CPUS_PER_TASK:-1}"
export NUMEXPR_NUM_THREADS="${SLURM_CPUS_PER_TASK:-1}"

cd "$HOME/optimization-project"

echo "Host: $(hostname)"
echo "Job:  $SLURM_JOB_ID  (preemptible)"
echo "GPU:  $CUDA_VISIBLE_DEVICES"
nvidia-smi --query-gpu=name,memory.total --format=csv,noheader

python -u src/main.py --resume-if-exists "$@"
