# test-local.ps1 - Quick local test script for Windows

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Case Closed - Local Test Suite      " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if venv exists
if (!(Test-Path "venv")) {
    Write-Host "Creating virtual environment..." -ForegroundColor Yellow
    python -m venv venv
    if ($LASTEXITCODE -ne 0) {
        Write-Host "X Failed to create virtual environment" -ForegroundColor Red
        Write-Host "  Make sure Python is installed and in PATH" -ForegroundColor Red
        exit 1
    }
    Write-Host "✓ Virtual environment created" -ForegroundColor Green
}

# Activate venv
Write-Host "Activating virtual environment..." -ForegroundColor Yellow
& ".\venv\Scripts\Activate.ps1"

# Install dependencies
Write-Host "Installing dependencies..." -ForegroundColor Yellow
pip install -q -r requirements.txt
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Dependencies installed" -ForegroundColor Green
} else {
    Write-Host "X Failed to install dependencies" -ForegroundColor Red
    exit 1
}

# Test syntax
Write-Host ""
Write-Host "Checking agent.py syntax..." -ForegroundColor Yellow
python -m py_compile agent.py
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Syntax check passed" -ForegroundColor Green
} else {
    Write-Host "X Syntax error found in agent.py" -ForegroundColor Red
    exit 1
}

# Test imports
Write-Host "Checking imports..." -ForegroundColor Yellow
python -c "from agent import app; print('OK')" 2>&1 | Out-Null
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ All imports successful" -ForegroundColor Green
} else {
    Write-Host "X Import error detected" -ForegroundColor Red
    python -c "from agent import app"
    exit 1
}

# Test case_closed_game.py exists
if (!(Test-Path "case_closed_game.py")) {
    Write-Host "X case_closed_game.py not found" -ForegroundColor Red
    exit 1
}
Write-Host "✓ Required files present" -ForegroundColor Green

# Success summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  ✓ All tests passed!                 " -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

Write-Host "Your agent is ready to test!" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps to run a match:" -ForegroundColor Yellow
Write-Host "  1. Open 3 separate PowerShell windows" -ForegroundColor White
Write-Host ""
Write-Host "  2. Terminal 1 (Your Agent):" -ForegroundColor White
Write-Host "     .\venv\Scripts\activate" -ForegroundColor Cyan
Write-Host "     " -NoNewline
Write-Host '$env:PORT=5008' -ForegroundColor Cyan
Write-Host "     python agent.py" -ForegroundColor Cyan
Write-Host ""
Write-Host "  3. Terminal 2 (Sample Agent):" -ForegroundColor White
Write-Host "     .\venv\Scripts\activate" -ForegroundColor Cyan
Write-Host "     " -NoNewline
Write-Host '$env:PORT=5009' -ForegroundColor Cyan
Write-Host "     python sample_agent.py" -ForegroundColor Cyan
Write-Host ""
Write-Host "  4. Terminal 3 (Judge):" -ForegroundColor White
Write-Host "     .\venv\Scripts\activate" -ForegroundColor Cyan
Write-Host "     python judge_engine.py" -ForegroundColor Cyan
Write-Host ""
Write-Host "Or run automated match:" -ForegroundColor Yellow
Write-Host "  powershell -ExecutionPolicy Bypass -File run-local-match.ps1" -ForegroundColor Cyan
Write-Host ""
