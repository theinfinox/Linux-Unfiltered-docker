#!/bin/bash

IMAGE="linux-unfiltered"
BASE_PORT=2000
COUNT=60
PREFIX="student"

echo "Creating $COUNT student containers..."

# Loop through raw numbers 1 to 60 (no leading zeros here)
for i in $(seq 1 $COUNT); do
    # Format the username with 2 digits (e.g., student01, student08)
    USER=$(printf "${PREFIX}%02d" $i)
    
    # Calculate port using the raw number (avoiding the octal error)
    PORT=$((BASE_PORT + i))

    docker run -d \
      --name $USER \
      -p $PORT:22 \
      --memory="512m" \
      --memory-swap="512m" \
      --cpus="0.5" \
      --pids-limit=128 \
      $IMAGE

    docker exec $USER useradd -m -s /bin/bash -G students $USER
    docker exec $USER bash -c "echo '$USER:$USER' | chpasswd"
    # docker exec $USER chage -d 0 $USER

    echo "Created $USER  ->  SSH Port $PORT"
done

echo "All student containers created successfully."
echo "Total students created: $COUNT"