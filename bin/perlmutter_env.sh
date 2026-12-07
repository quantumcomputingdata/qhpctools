# perlmutter_env.sh - Python 3.14, CUDA-Q and MPI on Perlmutter (Dec 2026)
#
# SOURCE this file, don't run it (running it would change only a throwaway subshell):
#     source $HOME/apps/qhpctools/bin/perlmutter_env.sh
# Put that line at the end of ~/.bashrc.
#
# One-time, after the python module is loaded:  pip install cudaq
#
# Check that MPI works on a GPU node (should print 0 4, 1 4, 2 4, 3 4 in any order):
#     srun -n 4 python -c "from mpi4py import MPI; print(MPI.COMM_WORLD.Get_rank(), MPI.COMM_WORLD.Get_size())"
# A benchmark or workflow run must start with "Using 4 tasks", not "Using 1 tasks".

# Python 3.14 (CUDA-Q 0.17); its mpi4py is built on Cray MPICH
module load python/3.14-26.11.0

# OpenMPI was needed with the old Python 3.12 env; with 3.14 it stops the ranks from connecting
module unload openmpi 2>/dev/null
module load cray-mpich

# CUDA-Q's mgpu mode loads libmpi.so; let it find Cray MPICH's
export LD_LIBRARY_PATH=$CRAY_MPICH_DIR/lib:$CRAY_LD_LIBRARY_PATH:$LD_LIBRARY_PATH
