import requests
import sys
import time

# Quick test script to debug judge connection issues

PLAYER1_URL = "http://localhost:5008"
PLAYER2_URL = "http://localhost:5009"
TIMEOUT = 4

print("Testing connection to agents...")
print(f"Player 1 URL: {PLAYER1_URL}")
print(f"Player 2 URL: {PLAYER2_URL}")
print()

# Test Player 1
print("Testing Player 1...")
try:
    response = requests.get(PLAYER1_URL, timeout=TIMEOUT)
    print(f"  Status Code: {response.status_code}")
    print(f"  Response: {response.json()}")
    print("  ✓ Player 1 connection successful")
except requests.Timeout:
    print("  ✗ Player 1 timeout (took longer than 4 seconds)")
except requests.ConnectionError as e:
    print(f"  ✗ Player 1 connection error: {e}")
except Exception as e:
    print(f"  ✗ Player 1 error: {type(e).__name__}: {e}")

print()

# Test Player 2
print("Testing Player 2...")
try:
    response = requests.get(PLAYER2_URL, timeout=TIMEOUT)
    print(f"  Status Code: {response.status_code}")
    print(f"  Response: {response.json()}")
    print("  ✓ Player 2 connection successful")
except requests.Timeout:
    print("  ✗ Player 2 timeout (took longer than 4 seconds)")
except requests.ConnectionError as e:
    print(f"  ✗ Player 2 connection error: {e}")
except Exception as e:
    print(f"  ✗ Player 2 error: {type(e).__name__}: {e}")

print()
print("If both tests passed, the judge should work.")
print("If either failed, check:")
print("  1. Agents are still running")
print("  2. No firewall blocking localhost connections")
print("  3. Ports 5008 and 5009 are correct")
