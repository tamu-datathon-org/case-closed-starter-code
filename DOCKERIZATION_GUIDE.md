# Case Closed Agent - Dockerization Guide

Complete step-by-step guide to build, test, and verify your Docker container before submission.

---

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Understanding the Dockerfile](#understanding-the-dockerfile)
3. [Building the Docker Image](#building-the-docker-image)
4. [Testing the Container](#testing-the-container)
5. [Running Local Matches](#running-local-matches)
6. [Verifying Image Size](#verifying-image-size)
7. [Troubleshooting](#troubleshooting)
8. [Final Checklist](#final-checklist)

---

## Prerequisites

### Required Software

1. **Docker Desktop** (for Windows/Mac) or **Docker Engine** (for Linux)
   - Download: https://www.docker.com/products/docker-desktop
   - Verify installation:
     ```bash
     docker --version
     # Should output: Docker version 20.x.x or higher
     ```

2. **Python 3.12** (for local testing)
   ```bash
   python3 --version
   # Should output: Python 3.12.x
   ```

### Project Files Required

Ensure you have all these files in your directory:
```
case-closed-starter-code/
├── agent.py              # Your agent logic (main file)
├── case_closed_game.py   # Game state logic
├── requirements.txt      # Python dependencies
├── Dockerfile            # Container build instructions
├── .dockerignore         # Files to exclude from image
├── sample_agent.py       # Sample opponent for testing
├── judge_engine.py       # Match runner
└── local-tester.py       # API compliance tester
```

---

## Understanding the Dockerfile

Let's examine what your Dockerfile does:

```dockerfile
# Base image - Python 3.12 slim version (smaller size)
FROM python:3.12-slim

# Set working directory inside container
WORKDIR /app

# Copy your code into the container
COPY . .

# Copy requirements file
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Expose port 8080 for the Flask server
EXPOSE 8080

# Run the agent when container starts
CMD ["python", "agent.py"]
```

**Key Points:**
- Uses `python:3.12-slim` for smaller image size
- `--no-cache-dir` prevents pip from caching packages (saves space)
- Copies all files (filtered by `.dockerignore`)
- Exposes port 8080 (you can override with PORT env variable)

---

## Building the Docker Image

### Step 1: Navigate to Project Directory

```bash
cd /home/user/case-closed-starter-code
```

### Step 2: Build the Image

```bash
docker build -t case-closed-agent:latest .
```

**Explanation:**
- `docker build` - Command to build an image
- `-t case-closed-agent:latest` - Tags the image with name and version
- `.` - Build context (current directory)

**Expected Output:**
```
[+] Building 45.2s (10/10) FINISHED
 => [internal] load build definition from Dockerfile
 => [internal] load .dockerignore
 => [1/5] FROM docker.io/library/python:3.12-slim
 => [2/5] WORKDIR /app
 => [3/5] COPY . .
 => [4/5] COPY requirements.txt .
 => [5/5] RUN pip install --no-cache-dir -r requirements.txt
 => exporting to image
 => => naming to docker.io/library/case-closed-agent:latest
```

### Step 3: Verify the Build

```bash
docker images | grep case-closed-agent
```

**Expected Output:**
```
case-closed-agent   latest   abc123def456   2 minutes ago   200MB
```

---

## Testing the Container

### Test 1: Basic Container Run

Start your agent in a container:

```bash
docker run -p 5008:8080 --name my-agent case-closed-agent:latest
```

**Explanation:**
- `-p 5008:8080` - Maps host port 5008 to container port 8080
- `--name my-agent` - Names the container for easy reference
- `case-closed-agent:latest` - Image to run

**Expected Output:**
```
 * Serving Flask app 'agent'
 * Debug mode: on
WARNING: This is a development server.
 * Running on all addresses (0.0.0.0)
 * Running on http://127.0.0.1:8080
 * Running on http://172.17.0.2:8080
```

**In another terminal**, test the endpoint:

```bash
curl http://localhost:5008/
```

**Expected Response:**
```json
{"participant":"ParticipantX","agent_name":"AgentX"}
```

**Stop the container:**
```bash
docker stop my-agent
docker rm my-agent
```

### Test 2: Run with Custom Port

```bash
docker run -p 5008:5008 -e PORT=5008 --name my-agent case-closed-agent:latest
```

### Test 3: Run in Detached Mode (Background)

```bash
docker run -d -p 5008:8080 --name my-agent case-closed-agent:latest
```

**Check logs:**
```bash
docker logs my-agent
```

**Check if it's running:**
```bash
docker ps
```

**Stop and remove:**
```bash
docker stop my-agent
docker rm my-agent
```

---

## Running Local Matches

### Full Match Simulation

You need two agents running simultaneously to test a match.

#### Step 1: Start Your Agent in Docker

```bash
docker run -d -p 5008:8080 --name agent1 case-closed-agent:latest
```

#### Step 2: Start Sample Agent (Host)

**Option A - Using Docker for Both Agents:**

```bash
# Build sample agent image
docker build -t sample-agent:latest -f - . <<EOF
FROM python:3.12-slim
WORKDIR /app
COPY . .
RUN pip install --no-cache-dir Flask requests
ENV PORT=8080
CMD ["python", "sample_agent.py"]
EOF

# Run sample agent
docker run -d -p 5009:8080 --name agent2 sample-agent:latest
```

**Option B - Run Sample Agent on Host (Easier):**

```bash
# In a new terminal
python3 -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
pip install Flask requests
PORT=5009 python3 sample_agent.py
```

#### Step 3: Run the Judge Engine

```bash
# In a third terminal (on host)
source venv/bin/activate  # If using venv
python3 judge_engine.py
```

#### Step 4: Watch the Match

The judge engine will coordinate the match and display results:
```
Starting game between Agent 1 and Agent 2...
Turn 1: Both agents moved
Turn 2: Both agents moved
...
Agent 1 wins!
```

#### Step 5: Cleanup

```bash
# Stop Docker containers
docker stop agent1 agent2
docker rm agent1 agent2

# Or stop sample agent running on host (Ctrl+C)
```

---

## Verifying Image Size

### Check Current Image Size

```bash
docker images case-closed-agent:latest
```

**Output Format:**
```
REPOSITORY          TAG       IMAGE ID       CREATED          SIZE
case-closed-agent   latest    abc123def456   10 minutes ago   187MB
```

### Detailed Size Breakdown

```bash
docker history case-closed-agent:latest
```

**This shows each layer's size:**
```
IMAGE          CREATED        CREATED BY                                      SIZE
abc123def456   5 min ago      CMD ["python" "agent.py"]                       0B
def789ghi012   5 min ago      EXPOSE 8080                                     0B
ghi345jkl678   5 min ago      RUN pip install --no-cache-dir -r require...    15MB
jkl901mno234   5 min ago      COPY requirements.txt .                         15B
mno567pqr890   5 min ago      COPY . .                                        50KB
pqr123stu456   1 hour ago     WORKDIR /app                                    0B
stu789vwx012   2 days ago     /bin/sh -c #(nop)  CMD ["python3"]             0B
```

### Size Limit Compliance

**Maximum allowed: 5GB (5000MB)**

Your current image should be around **180-220MB**, well under the limit.

If your image exceeds 1GB, check:
1. `.dockerignore` is properly configured
2. No large model files or datasets included
3. Not using GPU-enabled PyTorch

---

## Troubleshooting

### Problem 1: Build Fails - Module Not Found

**Error:**
```
ERROR: Could not find a version that satisfies the requirement <package>
```

**Solution:**
- Check `requirements.txt` for typos
- Ensure package exists on PyPI
- Try building with `--no-cache`:
  ```bash
  docker build --no-cache -t case-closed-agent:latest .
  ```

### Problem 2: Container Starts But Crashes Immediately

**Check logs:**
```bash
docker logs my-agent
```

**Common causes:**
- Import errors (missing dependencies in requirements.txt)
- Syntax errors in agent.py
- Port already in use

**Solution:**
```bash
# Test syntax locally first
python3 -m py_compile agent.py

# Check if port is in use
lsof -i :5008  # Linux/Mac
netstat -ano | findstr :5008  # Windows
```

### Problem 3: Agent Doesn't Respond to Requests

**Error:**
```bash
curl http://localhost:5008/
curl: (52) Empty reply from server
```

**Solutions:**

1. **Check container is running:**
   ```bash
   docker ps
   ```

2. **Verify port mapping:**
   ```bash
   docker port my-agent
   # Should show: 8080/tcp -> 0.0.0.0:5008
   ```

3. **Check Flask is binding to 0.0.0.0:**
   - In `agent.py`, verify: `app.run(host="0.0.0.0", port=port)`

4. **Test from inside container:**
   ```bash
   docker exec -it my-agent curl http://localhost:8080/
   ```

### Problem 4: Image Size Too Large

**If image exceeds 500MB:**

1. **Check what's being copied:**
   ```bash
   # List files that will be copied
   docker build --no-cache -t test . 2>&1 | grep COPY
   ```

2. **Update `.dockerignore`:**
   ```
   __pycache__
   *.pyc
   *.pyo
   *.pyd
   .Python
   venv/
   env/
   .git/
   .vscode/
   *.ipynb
   *.h5
   *.pkl
   *.pth
   models/
   data/
   logs/
   *.log
   ```

3. **Use multi-stage build** (advanced):
   ```dockerfile
   # Build stage
   FROM python:3.12-slim as builder
   WORKDIR /app
   COPY requirements.txt .
   RUN pip install --user --no-cache-dir -r requirements.txt

   # Runtime stage
   FROM python:3.12-slim
   WORKDIR /app
   COPY --from=builder /root/.local /root/.local
   COPY . .
   ENV PATH=/root/.local/bin:$PATH
   CMD ["python", "agent.py"]
   ```

### Problem 5: Match Doesn't Start

**Symptoms:**
- Judge engine can't connect to agents
- Timeout errors

**Checklist:**

1. **Both agents running:**
   ```bash
   curl http://localhost:5008/
   curl http://localhost:5009/
   ```

2. **Ports not blocked by firewall**

3. **Judge engine using correct ports** (check judge_engine.py)

4. **Docker network issues** (try using host network):
   ```bash
   docker run --network host -e PORT=5008 case-closed-agent:latest
   ```

### Problem 6: CPU/Memory Issues During Build

**Error:**
```
The command '/bin/sh -c pip install ...' returned a non-zero code: 137
```

**Solutions:**

1. **Increase Docker resources:**
   - Docker Desktop → Settings → Resources
   - Increase Memory to 4GB+
   - Increase CPU to 2+ cores

2. **Build with lighter packages:**
   - Avoid full TensorFlow/PyTorch if not needed
   - Use CPU-only versions

---

## Final Checklist

Before submitting your agent, verify:

### ✅ Code Checklist

- [ ] `agent.py` has no syntax errors
  ```bash
  python3 -m py_compile agent.py
  ```

- [ ] All imports are in `requirements.txt`
  ```bash
  # Check imports in your code
  grep "^import\|^from" agent.py | grep -v "case_closed_game"
  ```

- [ ] No hardcoded paths or system-specific code

- [ ] Agent responds to all required endpoints:
  - `GET /` - Info endpoint
  - `POST /send-state` - Receive state
  - `GET /send-move` - Return move
  - `POST /end` - Game end notification

### ✅ Docker Checklist

- [ ] Image builds without errors
  ```bash
  docker build -t case-closed-agent:latest .
  ```

- [ ] Image size < 5GB (preferably < 500MB)
  ```bash
  docker images case-closed-agent:latest
  ```

- [ ] Container starts successfully
  ```bash
  docker run -d -p 5008:8080 --name test case-closed-agent:latest
  docker logs test
  ```

- [ ] Agent responds to health check
  ```bash
  curl http://localhost:5008/
  ```

- [ ] Successfully completes a local match
  ```bash
  # Run against sample_agent.py
  ```

- [ ] No GPU dependencies (TensorFlow, CUDA, etc.)

- [ ] `.dockerignore` excludes unnecessary files

### ✅ Testing Checklist

- [ ] Run `local-tester.py` successfully
  ```bash
  python3 local-tester.py
  ```

- [ ] Win rate against `sample_agent.py` > 50%

- [ ] Agent doesn't timeout (moves return quickly)

- [ ] Handles edge cases (corners, enclosed spaces)

- [ ] Boost usage is strategic

### ✅ Submission Checklist

- [ ] `PARTICIPANT` and `AGENT_NAME` updated in `agent.py`

- [ ] All code committed to Git

- [ ] Repository is public or accessible to judges

- [ ] No sensitive data (API keys, credentials) in code

- [ ] `README.md` updated with strategy description (optional)

---

## Quick Reference Commands

### Build and Test Flow

```bash
# 1. Build image
docker build -t case-closed-agent:latest .

# 2. Check size
docker images case-closed-agent:latest

# 3. Run agent
docker run -d -p 5008:8080 --name agent1 case-closed-agent:latest

# 4. Test endpoint
curl http://localhost:5008/

# 5. Check logs
docker logs agent1

# 6. Stop and remove
docker stop agent1 && docker rm agent1

# 7. Clean up all containers
docker stop $(docker ps -aq) && docker rm $(docker ps -aq)

# 8. Remove unused images
docker image prune -a
```

### Local Match Testing

```bash
# Terminal 1: Your agent in Docker
docker run -p 5008:8080 case-closed-agent:latest

# Terminal 2: Sample agent
PORT=5009 python3 sample_agent.py

# Terminal 3: Judge engine
python3 judge_engine.py

# Cleanup
docker stop $(docker ps -q)
```

---

## Additional Resources

- **Docker Documentation:** https://docs.docker.com/
- **Flask Documentation:** https://flask.palletsprojects.com/
- **Python Packaging:** https://packaging.python.org/
- **Docker Best Practices:** https://docs.docker.com/develop/dev-best-practices/

---

## Getting Help

If you encounter issues:

1. **Check logs first:**
   ```bash
   docker logs <container-name>
   ```

2. **Inspect running container:**
   ```bash
   docker exec -it <container-name> /bin/bash
   ```

3. **Test locally without Docker:**
   ```bash
   python3 agent.py
   ```

4. **Rebuild from scratch:**
   ```bash
   docker build --no-cache -t case-closed-agent:latest .
   ```

---

Good luck with your Case Closed agent! 🕵️
