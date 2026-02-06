#!/bin/bash

IMAGE="linux-unfiltered"
BASE_PORT=2000
COUNT=2
PREFIX="student"

echo "Creating $COUNT student containers..."

for i in $(seq -f "%02g" 1 $COUNT); do
    USER="${PREFIX}${i}"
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

    echo "Created $USER  →  SSH Port $PORT"
done

echo "All student containers created successfully."
echo "Total students created: $COUNT"