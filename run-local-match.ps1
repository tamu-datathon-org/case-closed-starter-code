# run-local-match.ps1 - Automated local match runner for Windows

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   Case Closed - Automated Match      " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Activate venv
if (!(Test-Path "venv")) {
    Write-Host "Virtual environment not found. Run test-local.ps1 first." -ForegroundColor Red
    exit 1
}

Write-Host "Activating virtual environment..." -ForegroundColor Yellow
& ".\venv\Scripts\Activate.ps1"

# Kill any existing agents on ports 5008/5009
Write-Host "Checking for existing agents..." -ForegroundColor Yellow
$existingConnections = netstat -ano | Select-String ":5008" -Context 0,0
if ($existingConnections) {
    Write-Host "  Port 5008 is in use. Attempting to free it..." -ForegroundColor Yellow
}
$existingConnections = netstat -ano | Select-String ":5009" -Context 0,0
if ($existingConnections) {
    Write-Host "  Port 5009 is in use. Attempting to free it..." -ForegroundColor Yellow
}

# Start Agent 1 in background
Write-Host ""
Write-Host "Starting Agent 1 (your agent) on port 5008..." -ForegroundColor Yellow
$agent1Job = Start-Job -ScriptBlock {
    param($path)
    Set-Location $path
    & ".\venv\Scripts\Activate.ps1"
    $env:PORT = 5008
    python agent.py
} -ArgumentList (Get-Location).Path

Start-Sleep -Seconds 3

# Start Agent 2 in background
Write-Host "Starting Agent 2 (sample agent) on port 5009..." -ForegroundColor Yellow
$agent2Job = Start-Job -ScriptBlock {
    param($path)
    Set-Location $path
    & ".\venv\Scripts\Activate.ps1"
    $env:PORT = 5009
    python sample_agent.py
} -ArgumentList (Get-Location).Path

Start-Sleep -Seconds 3

# Test both agents
Write-Host ""
Write-Host "Testing Agent 1..." -ForegroundColor Cyan
$maxRetries = 5
$retryCount = 0
$agent1Ready = $false

while ($retryCount -lt $maxRetries -and !$agent1Ready) {
    try {
        $response1 = Invoke-WebRequest -Uri "http://localhost:5008/" -UseBasicParsing -TimeoutSec 2
        Write-Host "✓ Agent 1 responding: $($response1.Content)" -ForegroundColor Green
        $agent1Ready = $true
    } catch {
        $retryCount++
        if ($retryCount -lt $maxRetries) {
            Write-Host "  Waiting for Agent 1... (attempt $retryCount/$maxRetries)" -ForegroundColor Yellow
            Start-Sleep -Seconds 2
        }
    }
}

if (!$agent1Ready) {
    Write-Host "X Agent 1 failed to start" -ForegroundColor Red
    Write-Host ""
    Write-Host "Agent 1 output:" -ForegroundColor Yellow
    Receive-Job -Job $agent1Job
    Stop-Job -Job $agent1Job
    Stop-Job -Job $agent2Job
    Remove-Job -Job $agent1Job -Force
    Remove-Job -Job $agent2Job -Force
    exit 1
}

Write-Host "Testing Agent 2..." -ForegroundColor Cyan
$retryCount = 0
$agent2Ready = $false

while ($retryCount -lt $maxRetries -and !$agent2Ready) {
    try {
        $response2 = Invoke-WebRequest -Uri "http://localhost:5009/" -UseBasicParsing -TimeoutSec 2
        Write-Host "✓ Agent 2 responding: $($response2.Content)" -ForegroundColor Green
        $agent2Ready = $true
    } catch {
        $retryCount++
        if ($retryCount -lt $maxRetries) {
            Write-Host "  Waiting for Agent 2... (attempt $retryCount/$maxRetries)" -ForegroundColor Yellow
            Start-Sleep -Seconds 2
        }
    }
}

if (!$agent2Ready) {
    Write-Host "X Agent 2 failed to start" -ForegroundColor Red
    Write-Host ""
    Write-Host "Agent 2 output:" -ForegroundColor Yellow
    Receive-Job -Job $agent2Job
    Stop-Job -Job $agent1Job
    Stop-Job -Job $agent2Job
    Remove-Job -Job $agent1Job -Force
    Remove-Job -Job $agent2Job -Force
    exit 1
}

# Run judge
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "       STARTING MATCH                   " -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

python judge_engine.py

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "       MATCH COMPLETE                   " -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

# Show agent logs
Write-Host "Agent 1 output (last 10 lines):" -ForegroundColor Yellow
$agent1Output = Receive-Job -Job $agent1Job
if ($agent1Output) {
    $agent1Output | Select-Object -Last 10
} else {
    Write-Host "  (no output)" -ForegroundColor Gray
}

Write-Host ""
Write-Host "Agent 2 output (last 10 lines):" -ForegroundColor Yellow
$agent2Output = Receive-Job -Job $agent2Job
if ($agent2Output) {
    $agent2Output | Select-Object -Last 10
} else {
    Write-Host "  (no output)" -ForegroundColor Gray
}

# Cleanup
Write-Host ""
Write-Host "Stopping agents..." -ForegroundColor Yellow
Stop-Job -Job $agent1Job -ErrorAction SilentlyContinue
Stop-Job -Job $agent2Job -ErrorAction SilentlyContinue
Remove-Job -Job $agent1Job -Force -ErrorAction SilentlyContinue
Remove-Job -Job $agent2Job -Force -ErrorAction SilentlyContinue

Write-Host "✓ Match test complete!" -ForegroundColor Green
Write-Host ""
