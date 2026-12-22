#!/usr/bin/env bash

set -u

NEW_IMAGE="${1:-}"

APP_NAME="devops-capstone-app"
CANDIDATE_NAME="devops-capstone-candidate"

APP_PORT="5000"
CANDIDATE_PORT="5001"

if [[ -z "$NEW_IMAGE" ]]; then
    echo "ERROR: Docker image argument is missing."
    exit 1
fi

echo "======================================"
echo " DevOps Capstone Deployment"
echo "======================================"
echo "New image: $NEW_IMAGE"

# Check whether the old application container exists.
OLD_IMAGE_ID=""

if docker inspect "$APP_NAME" >/dev/null 2>&1; then
    OLD_IMAGE_ID=$(docker inspect \
        --format '{{.Image}}' "$APP_NAME")

    echo "Previous image ID: $OLD_IMAGE_ID"
else
    echo "No previous application container found."
fi

# Function to verify application health.
wait_for_health() {
    local port="$1"

    for attempt in {1..15}; do
        if curl --silent --fail \
            "http://127.0.0.1:${port}/health" >/dev/null; then
            echo "Health check passed on port $port."
            return 0
        fi

        echo "Waiting for application... ($attempt/15)"
        sleep 2
    done

    echo "Health check failed on port $port."
    return 1
}

# Step 1: Pull the new image.
echo "Pulling new Docker image..."

if ! docker pull "$NEW_IMAGE"; then
    echo "ERROR: Could not pull new image."
    exit 1
fi

# Step 2: Start candidate container on port 5001.
echo "Starting candidate container..."

docker rm -f "$CANDIDATE_NAME" >/dev/null 2>&1 || true

if ! docker run -d \
    --name "$CANDIDATE_NAME" \
    --restart no \
    -p "127.0.0.1:${CANDIDATE_PORT}:5000" \
    -e APP_ENV=production \
    "$NEW_IMAGE"; then

    echo "ERROR: Candidate container failed to start."
    exit 1
fi

# Step 3: Verify candidate before replacing old container.
if ! wait_for_health "$CANDIDATE_PORT"; then
    echo "Candidate deployment failed."
    docker logs "$CANDIDATE_NAME" || true
    docker rm -f "$CANDIDATE_NAME" || true

    echo "Previous application remains untouched."
    exit 1
fi

echo "Candidate application is healthy."

# Step 4: Remove candidate and replace old container.
docker rm -f "$CANDIDATE_NAME"

docker rm -f "$APP_NAME" >/dev/null 2>&1 || true

echo "Starting new production container..."

if docker run -d \
    --name "$APP_NAME" \
    --restart unless-stopped \
    -p "127.0.0.1:${APP_PORT}:5000" \
    -e APP_ENV=production \
    "$NEW_IMAGE" &&
    docker network connect capstone-monitoring "$APP_NAME"; then

    if wait_for_health "$APP_PORT" &&
       curl --silent --fail \
           http://127.0.0.1/health >/dev/null; then

        echo "======================================"
        echo " DEPLOYMENT SUCCESSFUL"
        echo "======================================"
        docker ps --filter "name=$APP_NAME"
        exit 0
    fi
fi

# Step 5: New deployment failed. Restore previous image.
echo "======================================"
echo " DEPLOYMENT FAILED"
echo " Starting rollback..."
echo "======================================"

docker rm -f "$APP_NAME" >/dev/null 2>&1 || true

if [[ -n "$OLD_IMAGE_ID" ]]; then

        if docker run -d \
        --name "$APP_NAME" \
        --restart unless-stopped \
        -p "127.0.0.1:${APP_PORT}:5000" \
        -e APP_ENV=production \
        "$OLD_IMAGE_ID" &&
       docker network connect capstone-monitoring "$APP_NAME"; then

        if wait_for_health "$APP_PORT" &&
           curl --silent --fail \
               http://127.0.0.1/health >/dev/null; then

            echo "ROLLBACK SUCCESSFUL."
            echo "Previous application has been restored."
            exit 1
        fi
    fi

    echo "CRITICAL: Automatic rollback failed."
    docker logs "$APP_NAME" || true
    exit 2

else
    echo "No previous image available for rollback."
    echo "This was the first deployment."
    exit 2
fi