#!/bin/bash
# TD6 Regression — R2 TLS hardening

echo "========================================"
echo "R2 — TLS Hardening (legacy disabled)"
echo "Time: $(date '+%Y-%m-%d %H:%M:%S')"
echo "========================================"

# Test 1 : TLS 1.0 rejected
echo ""
echo "[R2.1] TLS 1.0 should be rejected"
openssl s_client -connect 10.10.20.10:443 -tls1 </dev/null 2>&1 | grep -iqE "handshake failure|alert|wrong version|unsupported protocol"
if [ $? -eq 0 ]; then
    echo "✅ PASS — TLS 1.0 rejected"
else
    echo "❌ FAIL — TLS 1.0 accepted (SECURITY ISSUE)"
fi

# Test 2 : TLS 1.2 accepted
echo ""
echo "[R2.2] TLS 1.2 should be accepted"
openssl s_client -connect 10.10.20.10:443 -tls1_2 </dev/null 2>&1 | grep -q "CONNECTED"
if [ $? -eq 0 ]; then
    echo "✅ PASS — TLS 1.2 accepted"
else
    echo "❌ FAIL — TLS 1.2 rejected"
fi

echo "========================================"
