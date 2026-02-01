#!/bin/sh

# Default values for CPU allocation
NODES=1
TIME="00:15:00"
#QUEUE="regular"
QUEUE="debug --qos=debug"
ACCOUNT=""

# Parse command-line options
while getopts "A:N:t:" opt; do
  case $opt in
    A) ACCOUNT=$OPTARG ;;
    N) NODES=$OPTARG ;;
    t)
      # Normalize time format to hh:mm:ss
      if echo "$OPTARG" | grep -qE '^[0-9]+:[0-9]{2}$'; then
        TIME="${OPTARG}:00"
      else
        TIME="$OPTARG"
      fi
      ;;
    *) echo "Usage: $0 [-A account] [-N nodes] [-t time]" >&2
       exit 1 ;;
  esac
done

# Use provided account or get default
if [ -z "$ACCOUNT" ]; then
  ACCOUNT=$(sacctmgr show user $USER format=defaultaccount -n | tr -d ' ')
fi

echo "... allocating CPU nodes"
echo "Nodes: $NODES"
echo "Time: $TIME"

echo ... salloc -C cpu -q $QUEUE -t $TIME -A $ACCOUNT -N $NODES

# CPU allocation command (no -G, and no -C gpu)
salloc -C cpu -q $QUEUE -t $TIME -A $ACCOUNT -N $NODES 

STATUS=$?

if [ $STATUS -ne 0 ]; then
	  echo "❌ Allocation failed. salloc exited with status $STATUS"
	  exit 1
else
	echo "✅ Allocation successful."

	# seens to NOT be needed ...
	#echo "💡 Run this to get on the compute node:"
	#echo "    srun --pty bash"
fi

