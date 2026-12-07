# Quantum-HPC Tools - qhpctools

This repository provides a set of tools, specific to the integration of quantum computing with classical HPC systems. These tools in scripts, utilities, libraries, documentation, and much more that complement existing packages such as Qiskit, CUDA-Q, MPI, etc. by providing functionlity to manage complex workflows within an environment.

This README also contains a "cheat sheet" for commands commonly used when working with HPC systems and SLURM.

## Installation

At the top level of your workspace, clone this repository and add the bin folder to your path (most likely added in your .bashrc file):
```
cd $HOME
git clone https://github.com/quantumcomputingdata/qhpctools.git
export PATH="$HOME/apps/qhpctools/bin:$HOME/bin"
```

## Scripts

The **bin** directory contains several useful commands for working with Slurm on NERSC systems.

### perlmutter_env.sh - Python, CUDA-Q and MPI setup after login

Loads Python 3.14 and Cray MPICH, and lets CUDA-Q find the MPI library for multi-GPU (mgpu) runs. Source it (don't run it), for example as the last line of your .bashrc:
```bash
source $HOME/apps/qhpctools/bin/perlmutter_env.sh
```
Don't also `module load openmpi`: the Python 3.14 mpi4py is built on Cray MPICH. Check on a GPU node that MPI connects the ranks (should print `0 4` to `3 4`, not `0 1` four times):
```bash
srun -n 4 python -c "from mpi4py import MPI; print(MPI.COMM_WORLD.Get_rank(), MPI.COMM_WORLD.Get_size())"
```

### alloc_gpus.sh - Allocate Interactive GPU Nodes

Allocates interactive GPU nodes on Perlmutter. All arguments are optional.

| Argument | Description | Default |
|----------|-------------|---------|
| `-A account` | NERSC project account | User's default account |
| `-N nodes` | Number of nodes | 1 |
| `-G gpus` | GPUs per node (not total) | 4 |
| `-t time` | Time limit (hh:mm:ss) | 00:15:00 |

Examples:
```bash
alloc_gpus.sh                        # 1 node, 4 GPUs, 15 min, default account
alloc_gpus.sh -t 01:00:00            # 1 node, 4 GPUs, 1 hour
alloc_gpus.sh -N 2 -G 4 -t 00:30:00  # 2 nodes, 4 GPUs each (8 total), 30 min
alloc_gpus.sh -A m1234 -G 2          # specific account, 2 GPUs
```

### alloc_cpus.sh - Allocate Interactive CPU Nodes

Allocates interactive CPU nodes on Perlmutter. All arguments are optional.

| Argument | Description | Default |
|----------|-------------|---------|
| `-A account` | NERSC project account | User's default account |
| `-N nodes` | Number of nodes | 1 |
| `-t time` | Time limit (hh:mm:ss) | 00:15:00 |

Examples:
```bash
alloc_cpus.sh                    # 1 node, 15 min, default account
alloc_cpus.sh -t 00:30:00        # 1 node, 30 min
alloc_cpus.sh -A m1234 -N 2      # specific account, 2 nodes
```

### mon_job.sh - Monitor Running Job

Monitors a running job, waiting for completion while tailing its logfile.
```bash
mon_job.sh <job_id>
```

---

## Slurm / NERSC Quick Cheat Sheet

This repo uses **Slurm** on NERSC systems (e.g. Perlmutter).  
Below are the most commonly used commands for submitting jobs, checking status, and inspecting job details.

The list is ordered from **quick & common** to **more detailed**.

## 1. Submit jobs (most common)

Submit a batch script:
```
sbatch run_job.sh
```
Override resources or account:
```
sbatch -G 4 -t 02:00:00 -A m1234 run_job.sh
```
Enable email notifications (uses your account email by default):
```
sbatch --mail-type=END,FAIL run_job.sh
```
Notes:

* Command-line options override `#SBATCH` lines in the script
* If `-A/--account` is omitted, Slurm uses your default NERSC project account
* If `--mail-user` is omitted, Slurm uses your NERSC account email
* If `--mail-type` is omitted, no mail is sent

## 2. Check the queue (quick status)

Show **your** jobs:
```
squeue -u $USER
```
Show **all** jobs:
```
squeue
```
Readable custom format:
```
squeue -o "%.18i %.10a %.8u %.2t %.10M %j"
```
Columns shown:

* JobID
* Account
* User
* State
* Runtime
* Job name

## 3. Inspect a specific job (running or pending)

Quick summary:
```
squeue -j <jobid>
```
Incude account explicitly:
```
squeue -j <jobid> -o "%.18i %.10a %.8u %.2t %.10M %j"
```
Full job details:
```
scontrol show job <jobid>
```
Look for fields such as:

* `Account=`
* `UserId=`
* `Gres=`
* `NodeList=`
* `RunTime=`

## 4. After a job finishes (accounting info)

Basic job history:
```
sacct -j <jobid>
```
More useful format:
```
sacct -j <jobid> --format=JobID,JobName%30,User,Account,State,Elapsed
```
Good for:

* confirming which account was charged
* checking runtime
* seeing exit state

## 5. Cancel jobs

Cancel a specific job:
```
scancel <jobid>
```
Cancel all your jobs:
```
scancel -u $USER
```

## Notes & Best Practices

* Only scripts that call `sbatch` need to care about Slurm options (`-A`, `-G`, `-t`, etc.)
* Lower-level scripts should rely on Slurm environment variables (e.g. `SLURM_JOB_ID`, `SLURM_NTASKS`)
* Inside a running allocation, prefer `srun` for launching MPI work
* For full details, consult NERSC and Slurm documentation

