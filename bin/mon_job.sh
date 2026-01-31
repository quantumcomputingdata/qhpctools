#!/bin/bash

# Usage: ./watch-job.sh <jobid>

jobid=$1
outfile="slurm-${jobid}.out"

echo "Waiting for job $jobid to start..."

# Wait until job starts running
while true; do
  state=$(squeue -j "$jobid" -h -o "%T")
  if [[ "$state" == "RUNNING" || "$state" == "COMPLETING" ]]; then
    echo "Job $jobid is running. Attaching to output file: $outfile"
    break
  fi
  sleep 5
done

# Wait until output file is created
while [ ! -f "$outfile" ]; do
  sleep 2
done

# Tail the log file
tail -f "$outfile"
