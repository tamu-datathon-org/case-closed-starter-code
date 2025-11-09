#!/bin/bash
# Case Closed - Local Match Runner
# Runs a complete match between your agent and the sample agent

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔═══════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   Case Closed - Local Match Runner   ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════╝${NC}"
echo ""

# Configuration
AGENT1_IMAGE="case-closed-agent"
AGENT1_CONTAINER="agent1"
AGENT1_PORT=5008

AGENT2_CONTAINER="agent2"
AGENT2_PORT=5009

print_step() {
    echo -e "\n${YELLOW}▶ $1${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

# Cleanup function
cleanup() {
    print_step "Stopping containers..."
    docker stop $AGENT1_CONTAINER 2>/dev/null || true
    docker rm $AGENT1_CONTAINER 2>/dev/null || true
    docker stop $AGENT2_CONTAINER 2>/dev/null || true
    docker rm $AGENT2_CONTAINER 2>/dev/null || true
}

# Trap cleanup on exit
trap cleanup EXIT

# Check if image exists
print_step "Checking if Docker image exists..."
if docker images | grep -q $AGENT1_IMAGE; then
    print_success "Image found: $AGENT1_IMAGE"
else
    print_error "Image not found. Building..."
    docker build -t $AGENT1_IMAGE:latest .
fi

# Cleanup previous runs
cleanup

# Start Agent 1 (your agent)
print_step "Starting Agent 1 (your agent) on port $AGENT1_PORT..."
docker run -d -p $AGENT1_PORT:8080 --name $AGENT1_CONTAINER $AGENT1_IMAGE:latest
sleep 2

if ! docker ps | grep -q $AGENT1_CONTAINER; then
    print_error "Agent 1 failed to start"
    docker logs $AGENT1_CONTAINER
    exit 1
fi
print_success "Agent 1 running"

# Build and start Agent 2 (sample agent)
print_step "Building Agent 2 (sample agent)..."
docker build -t sample-agent:latest -f - . <<'EOF'
FROM python:3.12-slim
WORKDIR /app
COPY sample_agent.py .
COPY case_closed_game.py .
RUN pip install --no-cache-dir Flask requests
ENV PORT=8080
CMD ["python", "sample_agent.py"]
EOF

print_step "Starting Agent 2 (sample agent) on port $AGENT2_PORT..."
docker run -d -p $AGENT2_PORT:8080 --name $AGENT2_CONTAINER sample-agent:latest
sleep 2

if ! docker ps | grep -q $AGENT2_CONTAINER; then
    print_error "Agent 2 failed to start"
    docker logs $AGENT2_CONTAINER
    exit 1
fi
print_success "Agent 2 running"

# Test both agents
print_step "Testing agent endpoints..."

RESPONSE1=$(curl -s http://localhost:$AGENT1_PORT/ || echo "FAILED")
if echo "$RESPONSE1" | grep -q "participant"; then
    print_success "Agent 1 responding: $RESPONSE1"
else
    print_error "Agent 1 not responding correctly"
    exit 1
fi

RESPONSE2=$(curl -s http://localhost:$AGENT2_PORT/ || echo "FAILED")
if echo "$RESPONSE2" | grep -q "participant"; then
    print_success "Agent 2 responding: $RESPONSE2"
else
    print_error "Agent 2 not responding correctly"
    exit 1
fi

# Check if judge_engine.py exists
if [ ! -f "judge_engine.py" ]; then
    print_error "judge_engine.py not found"
    exit 1
fi

# Check if Python dependencies are installed
print_step "Checking Python dependencies..."
if ! python3 -c "import flask" 2>/dev/null; then
    print_error "Flask not installed. Installing..."
    pip install Flask requests
fi

# Run the match
print_step "Starting match..."
echo ""
echo -e "${GREEN}════════════════════════════════════════${NC}"
echo -e "${GREEN}         MATCH IN PROGRESS              ${NC}"
echo -e "${GREEN}════════════════════════════════════════${NC}"
echo ""

# Run judge engine
python3 judge_engine.py

echo ""
echo -e "${GREEN}════════════════════════════════════════${NC}"
echo -e "${GREEN}          MATCH COMPLETE                ${NC}"
echo -e "${GREEN}════════════════════════════════════════${NC}"
echo ""

# Show logs
print_step "Agent 1 logs (last 20 lines):"
docker logs --tail 20 $AGENT1_CONTAINER

echo ""
print_step "Agent 2 logs (last 20 lines):"
docker logs --tail 20 $AGENT2_CONTAINER

echo ""
print_success "Match complete! Check the output above for results."
echo ""

# Cleanup will happen automatically via trap
