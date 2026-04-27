#!/bin/bash
#SBATCH --account=msml604-class
#SBATCH --partition=standard
#SBATCH --qos=scavenger
#SBATCH --time=08:00:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=16G
#SBATCH --requeue
#SBATCH --signal=B:USR1@120
#SBATCH --job-name=cpu-job
#SBATCH --output=/home/rayhanbp/scratch.msml604/logs/%x-%j.out
#SBATCH --error=/home/rayhanbp/scratch.msml604/logs/%x-%j.err

# Free CPU job under scavenger QoS (UsageFactor 0.0 — bills 0 kSU).
# Preemptible: a higher-priority job can kill this and Slurm will requeue it.
# Implement checkpoint-and-resume in your code if it runs longer than ~15 min.
# The USR1 trap below is a 2-minute graceful-shutdown window for that.

set -euo pipefail

# Trap USR1 so the process can flush a checkpoint before being killed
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
echo "CPUs: $SLURM_CPUS_PER_TASK   Mem: ${SLURM_MEM_PER_NODE}M"

# Replace with the actual entrypoint. --resume-if-exists pattern keeps
# requeued runs from starting over.
python -u src/main.py --resume-if-exists "$@"
