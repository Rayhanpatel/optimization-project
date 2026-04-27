# optimization-project

MSML604 final project — convex optimization study.
University of Maryland, Spring 2026.

> **Status:** scaffolding only. Topic, methodology, and results sections will
> be filled in once the abstract-pinned topic is locked.

## Repository layout

```
optimization-project/
├── README.md           this file
├── requirements.txt    pip-installable deps (layered on the pytorch/2.0.1 module)
├── src/                Python source modules; main.py is the entrypoint Slurm calls
├── notebooks/          Jupyter notebooks for experimentation and the report's figures
├── tests/              unit tests (optional — run with `pytest`)
├── experiments/        config files, hyperparameter sweeps, run manifests
├── report/             final PDF report goes here
├── slides/             final presentation deck goes here
└── slurm/              ready-to-edit submit scripts
    ├── debug.sh            10-min smoke test, no GPU
    ├── cpu-scavenger.sh    8-hr free CPU job (preemptible)
    └── gpu-scavenger.sh    8-hr free A100 job (preemptible)
```

## Setup (Zaratan)

The project assumes the [Zaratan HPC cluster](https://hpcc.umd.edu/) and the
`msml604-class` Slurm allocation. To recreate the environment from scratch:

```bash
module load pytorch/2.0.1
python -m venv --system-site-packages ~/envs/main
source ~/envs/main/bin/activate
pip install --no-cache-dir -r requirements.txt
python -m ipykernel install --user --name optimization-project \
       --display-name "MSML604 (cvxpy/torch)"
```

The venv layers `cvxpy` + scientific extras on top of the spack-built
`pytorch/2.0.1` module (which itself bundles Python 3.10.10, CUDA 12.3,
NCCL 2.18, OpenMPI 4.1.5). Torch and a few others are inherited from the
module rather than reinstalled, so the venv stays small (~500 MB).

## How to run

Always start from the repo root.

### Smoke test (debug partition, 10 min, no GPU)

```bash
sbatch slurm/debug.sh
```

### CPU job (free, preemptible — default for development)

```bash
sbatch slurm/cpu-scavenger.sh
```

Edit `--cpus-per-task`, `--mem`, and `--time` at the top of the script before
submitting. Logs land in `~/scratch.msml604/logs/<jobname>-<jobid>.out`.

### GPU job (1× A100, free, preemptible)

```bash
sbatch slurm/gpu-scavenger.sh
```

To target H100 instead, switch `--partition=gpu-h100` and `--gres=gpu:h100:1`
in the script (see comment at the top of the file).

### Tail logs

```bash
tail -f ~/scratch.msml604/logs/$(squeue -u $USER -h -o '%j-%i' | tail -1).out
```

### Notebook

```bash
salloc -p debug -t 02:00:00 --account=msml604-class
# on the allocated compute node:
module load pytorch/2.0.1
source ~/envs/main/bin/activate
jupyter lab --no-browser --ip=0.0.0.0 --port=8888
# then SSH-tunnel the port from your laptop
```

## Convex-optimization toolkit

Available in the venv:

- **cvxpy 1.7.5** with solvers **CLARABEL, OSQP, SCIPY, SCS** (all open-source)
- **scikit-learn 1.7.2** for classical ML and preprocessing
- **scipy 1.15.3** for numerical optimization (`scipy.optimize`)
- **torch 2.0.1** (CUDA 12.3) for any DL extension that ends up in scope

Commercial solvers (`gurobipy`, `mosek`) are NOT installed; add via pip if a
license becomes available.

## Topic, methodology, results, references

To be filled in once the topic is locked.
