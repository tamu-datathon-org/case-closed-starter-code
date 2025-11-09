#!/bin/bash
# Case Closed - Docker Testing Script
# This script automates building, testing, and running your agent

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
IMAGE_NAME="case-closed-agent"
TAG="latest"
CONTAINER_NAME="case-closed-test"
PORT_HOST=5008
PORT_CONTAINER=8080

echo -e "${BLUE}╔═══════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Case Closed - Docker Test Suite     ║${NC}"
echo -e "${BLUE}╔═══════════════════════════════════════╗${NC}"
echo ""

# Function to print step headers
print_step() {
    echo -e "\n${YELLOW}▶ $1${NC}"
}

# Function to print success
print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

# Function to print error
print_error() {
    echo -e "${RED}✗ $1${NC}"
}

# Cleanup function
cleanup() {
    print_step "Cleaning up existing containers..."
    docker stop $CONTAINER_NAME 2>/dev/null || true
    docker rm $CONTAINER_NAME 2>/dev/null || true
    print_success "Cleanup complete"
}

# Step 1: Syntax check
print_step "Step 1: Checking Python syntax..."
if python3 -m py_compile agent.py; then
    print_success "agent.py syntax is valid"
else
    print_error "Syntax error in agent.py"
    exit 1
fi

# Step 2: Build Docker image
print_step "Step 2: Building Docker image..."
echo "Command: docker build -t $IMAGE_NAME:$TAG ."
if docker build -t $IMAGE_NAME:$TAG .; then
    print_success "Docker image built successfully"
else
    print_error "Docker build failed"
    exit 1
fi

# Step 3: Check image size
print_step "Step 3: Checking image size..."
SIZE=$(docker images $IMAGE_NAME:$TAG --format "{{.Size}}")
echo "Image size: $SIZE"
SIZE_MB=$(docker images $IMAGE_NAME:$TAG --format "{{.Size}}" | grep -oE '[0-9]+' | head -1)
if [ "$SIZE_MB" -lt 1000 ]; then
    print_success "Image size is within acceptable limits ($SIZE)"
else
    print_error "Image size ($SIZE) may be too large. Consider optimization."
fi

# Step 4: Cleanup previous runs
cleanup

# Step 5: Start container
print_step "Step 4: Starting container..."
if docker run -d -p $PORT_HOST:$PORT_CONTAINER --name $CONTAINER_NAME $IMAGE_NAME:$TAG; then
    print_success "Container started"
    sleep 3  # Give it time to start
else
    print_error "Failed to start container"
    exit 1
fi

# Step 6: Check container status
print_step "Step 5: Checking container status..."
if docker ps | grep -q $CONTAINER_NAME; then
    print_success "Container is running"
else
    print_error "Container is not running"
    echo "Logs:"
    docker logs $CONTAINER_NAME
    cleanup
    exit 1
fi

# Step 7: Test health endpoint
print_step "Step 6: Testing health endpoint..."
sleep 2  # Give Flask time to start
RESPONSE=$(curl -s http://localhost:$PORT_HOST/ || echo "FAILED")

if echo "$RESPONSE" | grep -q "participant"; then
    print_success "Health check passed"
    echo "Response: $RESPONSE"
else
    print_error "Health check failed"
    echo "Response: $RESPONSE"
    echo "Container logs:"
    docker logs $CONTAINER_NAME
    cleanup
    exit 1
fi

# Step 8: Show container logs
print_step "Step 7: Container logs (last 10 lines)..."
docker logs --tail 10 $CONTAINER_NAME

# Step 9: Summary
echo ""
echo -e "${GREEN}╔═══════════════════════════════════════╗${NC}"
echo -e "${GREEN}║     All Tests Passed! ✓               ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════╝${NC}"
echo ""
echo "Your agent is ready for testing!"
echo ""
echo "Next steps:"
echo "  1. Run a match against sample agent: ./run-match.sh"
echo "  2. Stop the container: docker stop $CONTAINER_NAME"
echo "  3. View logs: docker logs $CONTAINER_NAME"
echo "  4. Remove container: docker rm $CONTAINER_NAME"
echo ""
echo "Container is still running on port $PORT_HOST"
echo "Test it: curl http://localhost:$PORT_HOST/"
echo ""

# Ask if user wants to keep container running
read -p "Stop and remove container now? [y/N] " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    cleanup
    print_success "Container stopped and removed"
else
    echo "Container is still running. Stop it with: docker stop $CONTAINER_NAME"
fi
