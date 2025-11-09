# Case Closed - Quick Start Guide

**Fast track to building, testing, and running your agent in Docker.**

---

## ⚡ Quick Commands

### Option 1: Use Automated Scripts (Recommended)

```bash
# Test your Docker setup (builds, runs, tests)
./docker-test.sh

# Run a complete match against sample agent
./run-match.sh
```

### Option 2: Manual Commands

```bash
# 1. Build image
docker build -t case-closed-agent:latest .

# 2. Run container
docker run -d -p 5008:8080 --name my-agent case-closed-agent:latest

# 3. Test endpoint
curl http://localhost:5008/

# 4. View logs
docker logs my-agent

# 5. Stop and cleanup
docker stop my-agent && docker rm my-agent
```

---

## 📋 Pre-Flight Checklist

Before testing with Docker:

```bash
# 1. Check syntax
python3 -m py_compile agent.py

# 2. Verify requirements.txt includes all imports
cat requirements.txt

# 3. Check Docker is installed
docker --version
```

---

## 🧪 Testing Workflow

### Step 1: Build and Test Container

```bash
./docker-test.sh
```

**What it does:**
- ✓ Checks Python syntax
- ✓ Builds Docker image
- ✓ Verifies image size
- ✓ Starts container
- ✓ Tests health endpoint
- ✓ Shows logs

### Step 2: Run Local Match

```bash
./run-match.sh
```

**What it does:**
- ✓ Starts your agent in Docker
- ✓ Starts sample agent in Docker
- ✓ Runs judge engine
- ✓ Shows match results
- ✓ Displays logs from both agents
- ✓ Auto-cleanup after match

---

## 🐛 Common Issues & Fixes

### Issue: "docker: command not found"

**Fix:** Install Docker Desktop
- Mac/Windows: https://www.docker.com/products/docker-desktop
- Linux: `sudo apt-get install docker.io` or `brew install docker`

### Issue: Build fails with "permission denied"

**Fix:**
```bash
# Linux/Mac
sudo usermod -aG docker $USER
# Log out and log back in

# Or run with sudo
sudo docker build -t case-closed-agent:latest .
```

### Issue: Container exits immediately

**Fix:**
```bash
# Check logs
docker logs my-agent

# Common causes:
# 1. Syntax error → Run: python3 -m py_compile agent.py
# 2. Missing import → Add to requirements.txt
# 3. Port conflict → Use different port: -p 5010:8080
```

### Issue: "Port already in use"

**Fix:**
```bash
# Find what's using the port
lsof -i :5008  # Mac/Linux
netstat -ano | findstr :5008  # Windows

# Use different port
docker run -p 5010:8080 --name my-agent case-closed-agent:latest
```

### Issue: Image too large (> 500MB)

**Fix:**
```bash
# Check current size
docker images case-closed-agent:latest

# What's taking space?
docker history case-closed-agent:latest

# Verify .dockerignore excludes:
# - .git/, venv/, __pycache__/
# - *.md, *.log files
# - test files, sample agents

# Rebuild without cache
docker build --no-cache -t case-closed-agent:latest .
```

---

## 🔍 Debugging Commands

```bash
# View running containers
docker ps

# View all containers (including stopped)
docker ps -a

# Inspect container
docker inspect my-agent

# Execute command inside container
docker exec -it my-agent /bin/bash

# Test from inside container
docker exec my-agent curl http://localhost:8080/

# View real-time logs
docker logs -f my-agent

# Check image layers
docker history case-closed-agent:latest

# Remove all stopped containers
docker container prune

# Remove unused images
docker image prune -a
```

---

## 📦 What Gets Included in Docker Image?

**Included:**
- ✓ `agent.py` (your main code)
- ✓ `case_closed_game.py` (game logic)
- ✓ `requirements.txt` (dependencies)

**Excluded** (via `.dockerignore`):
- ✗ `.git/` (version control)
- ✗ `venv/` (virtual environment)
- ✗ `*.md` (documentation)
- ✗ Test files (`local-tester.py`, `sample_agent.py`)
- ✗ IDE files (`.vscode/`, `.idea/`)
- ✗ Python cache (`__pycache__/`, `*.pyc`)

---

## 🎯 Final Pre-Submission Test

Run these commands to verify everything works:

```bash
# 1. Clean build
docker build --no-cache -t case-closed-agent:latest .

# 2. Check size (should be < 500MB)
docker images case-closed-agent:latest

# 3. Run automated test
./docker-test.sh

# 4. Run match (should win > 50% against sample agent)
./run-match.sh

# 5. Verify no errors in logs
docker logs my-agent | grep -i error
```

If all pass ✓, you're ready to submit!

---

## 📚 Full Documentation

For detailed explanations and troubleshooting:
- **Complete Guide:** `DOCKERIZATION_GUIDE.md`
- **Game Rules:** `README.md`
- **Strategy Details:** See comments in `agent.py`

---

## 🚀 Next Steps After Testing

1. **Update participant info** in `agent.py`:
   ```python
   PARTICIPANT = "YourTeamName"
   AGENT_NAME = "YourAgentName"
   ```

2. **Commit changes:**
   ```bash
   git add .
   git commit -m "Final agent ready for submission"
   git push
   ```

3. **Submit** according to competition instructions

---

## 💡 Pro Tips

1. **Test early, test often** - Don't wait until deadline to dockerize

2. **Monitor image size** - Keep it under 500MB for fast builds
   ```bash
   docker images case-closed-agent:latest
   ```

3. **Use the scripts** - `docker-test.sh` catches most issues

4. **Check logs** - Always review logs after each test
   ```bash
   docker logs my-agent
   ```

5. **Version your images** - Tag with dates for easy rollback
   ```bash
   docker build -t case-closed-agent:2024-11-09 .
   ```

6. **Test on clean system** - Verify no dependencies on your local environment

---

Good luck! 🎮🏆
