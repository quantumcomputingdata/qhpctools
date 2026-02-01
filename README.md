# Quantum-HPC Tools - qhpctools

This repository provides a set of tools, specific to the integration of quantum computing with classical HPC systems. These tools in scripts, utilities, libraries, documentation, and much more that complement existing packages such as Qiskit, CUDA-Q, MPI, etc. by providing functionlity to manage complex workflows within an environment.

## Installation

At the top level of your workspace, clone this repository and add the bin folder to your path (most likely added in your .bashrc file):
```
cd $HOME
git clone https://github.com/quantumcomputingdata/qhpctools.git
export PATH="$HOME/apps/qhpctools/bin:$HOME/bin"
```

## Scripts

The **bin** directory contains several useful commands for working with Slurm on NERSC systems.
```
# Allocate some number of interactive GPUs, specified by number of nodes and GPUs per node and a time limit.
# Note that the -G argument is number of GPUs per node, and NOT the total GPUs as with the "s" commands described below.
alloc_gpus.sh       # arg defaults: -t 00:15:00 -N 1 -G 4

# Allocate some number of interactive CPUs, specified by number of nodes and a time limit.
alloc_cpus.sh       # arg defaults: -t 00:15:00 -N 1

# Monitor a running job, waiting for its completion, while tailing its logfile.
mon_job.sh job_id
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

