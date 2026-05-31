#!/bin/bash
# TD6 Regression — R1 Firewall default deny
 
echo "========================================"
echo "R1 — Firewall Default Deny Test"
echo "Time: $(date '+%Y-%m-%d %H:%M:%S')"
echo "========================================"
 
# Test 1 : HTTPS allowed
echo ""
echo "[R1.1] HTTPS to srv-web (should work)"
curl -sk https://10.10.20.10 -o /dev/null -w "HTTP %{http_code}\n" --connect-timeout 5
if [ $? -eq 0 ]; then
    echo "✅ PASS — HTTPS allowed"
else
    echo "❌ FAIL — HTTPS blocked"
fi
 
# Test 2 : MySQL blocked
echo ""
echo "[R1.2] MySQL 3306 to srv-web (should be blocked)"
timeout 3 nc -zv 10.10.20.10 3306 2>&1
if [ $? -ne 0 ]; then
    echo "✅ PASS — MySQL blocked"
else
    echo "❌ FAIL — MySQL allowed (firewall FAIL)"
fi
 
echo "========================================"
