#!/bin/sh

# Default values
NODES=1
GPUS_PER_NODE=4
TIME="00:15:00"
ACCOUNT=""

# Parse command-line options
while getopts "A:N:G:t:" opt; do
  case $opt in
    A) ACCOUNT=$OPTARG ;;
    N) NODES=$OPTARG ;;
    G) GPUS_PER_NODE=$OPTARG ;;
    t)
      # Normalize time format to hh:mm:ss
      if echo "$OPTARG" | grep -qE '^[0-9]+:[0-9]{2}$'; then
        TIME="${OPTARG}:00"
      else
        TIME="$OPTARG"
      fi
      ;;
    *) echo "Usage: $0 [-A account] [-N nodes] [-G gpus_per_node] [-t time]" >&2
       exit 1 ;;
  esac
done

# Build account argument only if provided
ACCOUNT_ARG=""
if [ -n "$ACCOUNT" ]; then
  ACCOUNT_ARG="-A $ACCOUNT"
fi

# Calculate total GPUs (simple example: NODES * GPUS_PER_NODE)
TOTAL_GPUS=$((NODES * GPUS_PER_NODE))

echo "... allocating GPU nodes"
echo "Nodes: $NODES"
echo "GPUs per node: $GPUS_PER_NODE"
echo "Total GPUs: $TOTAL_GPUS"
echo "Time: $TIME"

echo ... salloc -C gpu@hbm80g -q interactive -t $TIME $ACCOUNT_ARG -N $NODES -G $TOTAL_GPUS

# Sample allocation command
salloc -C gpu@hbm80g -q interactive -t $TIME $ACCOUNT_ARG -N $NODES -G $TOTAL_GPUS
