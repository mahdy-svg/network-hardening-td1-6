#!/bin/bash
# TD6 Regression — R4 IDS detection

echo "========================================"
echo "R4 — IDS Detection (Suricata alerts)"
echo "Time: $(date '+%Y-%m-%d %H:%M:%S')"
echo "========================================"

# Test 1 : Generate port scan
echo ""
echo "[R4.1] Generating port scan traffic..."
if ! command -v nmap &> /dev/null; then
    echo "⚠️  nmap not installed — install with: sudo apt install nmap"
    exit 1
fi
nmap -sS -p 1-10 10.10.20.10 >/dev/null 2>&1
echo "Port scan sent. Waiting 3s for Suricata to log..."
sleep 3

# Test 2 : Check alert on sensor-id
echo ""
echo "[R4.2] Checking for sid:9000003 in Suricata logs"
ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=no mahdysensor@10.10.20.50 \
    "sudo tail -50 /var/log/suricata/fast.log 2>/dev/null | grep 9000003" 2>&1 | grep -q "9000003"
if [ $? -eq 0 ]; then
    echo "✅ PASS — Port scan detected (sid:9000003)"
else
    echo "❌ FAIL — Port scan NOT detected (check Suricata service)"
fi

echo "========================================"
