# Local Testing Guide (No Docker Required)

**Complete guide to test your Case Closed agent locally on Windows/Mac/Linux without Docker.**

---

## 🚀 Quick Start (5 Minutes)

### **Step 1: Set Up Python Environment**

**Windows (PowerShell or Command Prompt):**

```powershell
# Navigate to your project
cd "C:\Users\FR33STYLE\OneDrive\Desktop\TAMU Datathon 25\case-closed-starter-code"

# Create virtual environment
python -m venv venv

# Activate it
.\venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt
```

**Mac/Linux:**

```bash
# Navigate to your project
cd ~/case-closed-starter-code

# Create virtual environment
python3 -m venv venv

# Activate it
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt
```

---

### **Step 2: Test Your Agent Alone**

**Windows:**

```powershell
# Run your agent on port 5008
$env:PORT=5008
python agent.py
```

**Mac/Linux:**

```bash
# Run your agent on port 5008
PORT=5008 python3 agent.py
```

**Expected Output:**
```
 * Serving Flask app 'agent'
 * Debug mode: on
WARNING: This is a development server.
 * Running on all addresses (0.0.0.0)
 * Running on http://127.0.0.1:5008
Press CTRL+C to quit
```

**In a NEW terminal/PowerShell window, test it:**

```powershell
# Windows
curl http://localhost:5008/

# Or use PowerShell's Invoke-WebRequest
Invoke-WebRequest -Uri http://localhost:5008/ | Select-Object -Expand Content
```

**Expected Response:**
```json
{"participant":"ParticipantX","agent_name":"AgentX"}
```

✅ **If you see this, your agent is working!**

---

### **Step 3: Run a Full Match**

You need **3 terminals** open simultaneously:

#### **Terminal 1: Your Agent (Port 5008)**

**Windows:**
```powershell
cd "C:\Users\FR33STYLE\OneDrive\Desktop\TAMU Datathon 25\case-closed-starter-code"
.\venv\Scripts\activate
$env:PORT=5008
python agent.py
```

**Mac/Linux:**
```bash
cd ~/case-closed-starter-code
source venv/bin/activate
PORT=5008 python3 agent.py
```

---

#### **Terminal 2: Sample Agent (Port 5009)**

**Windows:**
```powershell
cd "C:\Users\FR33STYLE\OneDrive\Desktop\TAMU Datathon 25\case-closed-starter-code"
.\venv\Scripts\activate
$env:PORT=5009
python sample_agent.py
```

**Mac/Linux:**
```bash
cd ~/case-closed-starter-code
source venv/bin/activate
PORT=5009 python3 sample_agent.py
```

---

#### **Terminal 3: Judge Engine**

**Windows:**
```powershell
cd "C:\Users\FR33STYLE\OneDrive\Desktop\TAMU Datathon 25\case-closed-starter-code"
.\venv\Scripts\activate
python judge_engine.py
```

**Mac/Linux:**
```bash
cd ~/case-closed-starter-code
source venv/bin/activate
python3 judge_engine.py
```

---

### **Expected Match Output:**

```
Starting Case Closed Match!
Agent 1 (http://localhost:5008): ParticipantX - AgentX
Agent 2 (http://localhost:5009): SampleParticipant - SampleAgent

Turn 1: Both agents moved successfully
Turn 2: Both agents moved successfully
Turn 3: Both agents moved successfully
...
Turn 47: Agent 2 crashed!

🏆 AGENT 1 WINS! 🏆

Final Score:
- Agent 1: Trail length 49, Alive: True
- Agent 2: Trail length 47, Alive: False
```

---

## 🛠️ Troubleshooting

### **Problem: "python: command not found"**

**Windows Fix:**
```powershell
# Try with python3
python3 -m venv venv

# Or use full path
C:\Python312\python.exe -m venv venv
```

**Check Python installation:**
```powershell
python --version
# Should show: Python 3.12.x or 3.11.x or 3.10.x
```

**If not installed:**
- Download from: https://www.python.org/downloads/
- Check "Add Python to PATH" during installation

---

### **Problem: "cannot be loaded because running scripts is disabled"**

**Windows PowerShell Fix:**

```powershell
# Run PowerShell as Administrator
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Then try again
.\venv\Scripts\activate
```

**Alternative (Use Command Prompt instead):**
```cmd
# Open Command Prompt (cmd.exe) instead of PowerShell
cd "C:\Users\FR33STYLE\OneDrive\Desktop\TAMU Datathon 25\case-closed-starter-code"
python -m venv venv
venv\Scripts\activate.bat
pip install -r requirements.txt
```

---

### **Problem: "ModuleNotFoundError: No module named 'flask'"**

**Fix:**
```powershell
# Make sure venv is activated first
.\venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Verify installation
pip list | findstr Flask
# Should show: Flask    3.x.x
```

---

### **Problem: "Address already in use" or Port 5008 is busy**

**Windows - Find what's using the port:**
```powershell
netstat -ano | findstr :5008
```

**Kill the process:**
```powershell
# Note the PID from netstat output, then:
taskkill /PID <PID> /F

# Example:
taskkill /PID 12345 /F
```

**Or use different ports:**
```powershell
# Terminal 1: Your agent on port 5010
$env:PORT=5010
python agent.py

# Terminal 2: Sample agent on port 5011
$env:PORT=5011
python sample_agent.py

# Terminal 3: Judge engine (you'll need to modify judge_engine.py to use 5010 and 5011)
```

---

### **Problem: "ImportError: cannot import name 'Game'"**

**Fix:**
```powershell
# Make sure case_closed_game.py is in the same directory
dir case_closed_game.py

# If missing, pull from git
git pull
```

---

### **Problem: Agent crashes with syntax error**

**Check syntax:**
```powershell
python -m py_compile agent.py
```

**If errors, the file might be corrupted. Re-pull from git:**
```powershell
git checkout agent.py
```

---

## 📊 Testing Checklist

Before considering your agent ready:

### ✅ **Basic Tests**

```powershell
# 1. Activate environment
.\venv\Scripts\activate

# 2. Check syntax
python -m py_compile agent.py
# Should complete with no output

# 3. Check dependencies
pip list
# Should show Flask and requests

# 4. Test agent starts
$env:PORT=5008
python agent.py
# Should show Flask server running

# 5. Test endpoint (in another terminal)
curl http://localhost:5008/
# Should return JSON with participant info
```

### ✅ **Match Tests**

- [ ] Run 5 matches against sample agent
- [ ] Win at least 3 out of 5 (60% win rate)
- [ ] No crashes or errors in logs
- [ ] Moves complete quickly (< 1 second per turn)
- [ ] Boosts are used strategically

### ✅ **Edge Case Tests**

Test your agent handles these scenarios:
- [ ] Being boxed into a corner
- [ ] Head-on collision avoidance
- [ ] Torus wraparound (edges of grid)
- [ ] Running out of space
- [ ] All boosts depleted

---

## 🎯 Quick Testing Script

Save this as `test-local.ps1` (Windows PowerShell):

```powershell
# test-local.ps1 - Quick local test script

Write-Host "Setting up environment..." -ForegroundColor Yellow

# Check if venv exists
if (!(Test-Path "venv")) {
    Write-Host "Creating virtual environment..." -ForegroundColor Cyan
    python -m venv venv
}

# Activate venv
Write-Host "Activating virtual environment..." -ForegroundColor Cyan
.\venv\Scripts\activate

# Install dependencies
Write-Host "Installing dependencies..." -ForegroundColor Cyan
pip install -q -r requirements.txt

# Test syntax
Write-Host "`nChecking agent.py syntax..." -ForegroundColor Yellow
python -m py_compile agent.py
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Syntax check passed" -ForegroundColor Green
} else {
    Write-Host "✗ Syntax error found" -ForegroundColor Red
    exit 1
}

# Test import
Write-Host "`nChecking imports..." -ForegroundColor Yellow
python -c "from agent import app; print('✓ Imports successful')"

Write-Host "`n" -ForegroundColor Green
Write-Host "════════════════════════════════════════" -ForegroundColor Green
Write-Host "  All tests passed! Ready to run." -ForegroundColor Green
Write-Host "════════════════════════════════════════" -ForegroundColor Green
Write-Host "`n"

Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "1. Terminal 1: `$env:PORT=5008; python agent.py"
Write-Host "2. Terminal 2: `$env:PORT=5009; python sample_agent.py"
Write-Host "3. Terminal 3: python judge_engine.py"
```

**Run it:**
```powershell
powershell -ExecutionPolicy Bypass -File test-local.ps1
```

---

## 🔧 Advanced: Automated Match Runner

Save this as `run-local-match.ps1`:

```powershell
# run-local-match.ps1 - Automated local match runner

Write-Host "Starting automated match test..." -ForegroundColor Cyan

# Activate venv
.\venv\Scripts\activate

# Start Agent 1 in background
Write-Host "Starting Agent 1 (port 5008)..." -ForegroundColor Yellow
$agent1 = Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PWD'; .\venv\Scripts\activate; `$env:PORT=5008; python agent.py" -PassThru -WindowStyle Minimized

Start-Sleep -Seconds 3

# Start Agent 2 in background
Write-Host "Starting Agent 2 (port 5009)..." -ForegroundColor Yellow
$agent2 = Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PWD'; .\venv\Scripts\activate; `$env:PORT=5009; python sample_agent.py" -PassThru -WindowStyle Minimized

Start-Sleep -Seconds 3

# Test both agents
Write-Host "Testing Agent 1..." -ForegroundColor Cyan
try {
    $response1 = Invoke-WebRequest -Uri http://localhost:5008/ -UseBasicParsing
    Write-Host "✓ Agent 1 responding: $($response1.Content)" -ForegroundColor Green
} catch {
    Write-Host "✗ Agent 1 not responding" -ForegroundColor Red
    Stop-Process -Id $agent1.Id -Force
    Stop-Process -Id $agent2.Id -Force
    exit 1
}

Write-Host "Testing Agent 2..." -ForegroundColor Cyan
try {
    $response2 = Invoke-WebRequest -Uri http://localhost:5009/ -UseBasicParsing
    Write-Host "✓ Agent 2 responding: $($response2.Content)" -ForegroundColor Green
} catch {
    Write-Host "✗ Agent 2 not responding" -ForegroundColor Red
    Stop-Process -Id $agent1.Id -Force
    Stop-Process -Id $agent2.Id -Force
    exit 1
}

# Run judge
Write-Host "`nStarting match..." -ForegroundColor Green
Write-Host "════════════════════════════════════════" -ForegroundColor Green
python judge_engine.py

Write-Host "`nMatch complete!" -ForegroundColor Green
Write-Host "════════════════════════════════════════" -ForegroundColor Green

# Cleanup
Write-Host "`nStopping agents..." -ForegroundColor Yellow
Stop-Process -Id $agent1.Id -Force -ErrorAction SilentlyContinue
Stop-Process -Id $agent2.Id -Force -ErrorAction SilentlyContinue

Write-Host "Done!" -ForegroundColor Green
```

**Run it:**
```powershell
powershell -ExecutionPolicy Bypass -File run-local-match.ps1
```

---

## 📝 Summary

**To test locally without Docker:**

1. **One-time setup:**
   ```powershell
   python -m venv venv
   .\venv\Scripts\activate
   pip install -r requirements.txt
   ```

2. **Every time you test:**
   - **Terminal 1:** `$env:PORT=5008; python agent.py`
   - **Terminal 2:** `$env:PORT=5009; python sample_agent.py`
   - **Terminal 3:** `python judge_engine.py`

3. **Or use the automated script:**
   ```powershell
   powershell -ExecutionPolicy Bypass -File run-local-match.ps1
   ```

---

## 🎮 What Success Looks Like

**When everything works:**

✅ All 3 terminals running without errors
✅ Judge engine shows turn-by-turn progress
✅ Match completes with a winner
✅ Your agent wins > 50% of matches
✅ No timeout errors or crashes

**Example winning output:**
```
Turn 50: Both agents moved successfully
Turn 51: Agent 2 crashed!

🏆 AGENT 1 WINS! 🏆
```

---

## 🚀 Once Local Testing Works

After successful local testing:

1. **Update participant info** in `agent.py`:
   ```python
   PARTICIPANT = "YourTeamName"
   AGENT_NAME = "YourAgentName"
   ```

2. **Commit your changes:**
   ```powershell
   git add agent.py
   git commit -m "Update participant info and test agent"
   git push
   ```

3. **Fix Docker issues** (or have a teammate with Mac/Linux build it)

4. **Submit** according to competition instructions

---

**No Docker needed for development and testing! 🎉**
