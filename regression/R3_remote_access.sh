#!/bin/bash
# TD6 Regression — R3 SSH hardening

echo "========================================"
echo "R3 — SSH Hardening (password disabled)"
echo "Time: $(date '+%Y-%m-%d %H:%M:%S')"
echo "========================================"

# Test 1 : Password auth disabled
echo ""
echo "[R3.1] SSH password auth should be denied"
timeout 5 ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password \
    -o StrictHostKeyChecking=no -o ConnectTimeout=3 \
    serveurmahdy@10.10.20.10 "echo test" 2>&1 | grep -q "Permission denied"
if [ $? -eq 0 ]; then
    echo "✅ PASS — Password auth denied"
else
    echo "❌ FAIL — Password auth accepted (SECURITY ISSUE)"
fi

# Test 2 : Key auth works
echo ""
echo "[R3.2] SSH key auth should work"
ssh -i ~/.ssh/td5_siteB -o ConnectTimeout=5 -o StrictHostKeyChecking=no \
    serveurmahdy@10.10.20.10 "echo 'SSH_KEY_OK'" 2>&1 | grep -q "SSH_KEY_OK"
if [ $? -eq 0 ]; then
    echo "✅ PASS — Key auth works"
else
    echo "⚠️  WARN — Key auth failed (check key path ~/.ssh/td5_siteB)"
fi

echo "========================================"
