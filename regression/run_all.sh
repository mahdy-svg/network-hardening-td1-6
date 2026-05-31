#!/bin/bash
# TD6 Master Regression Suite

TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
RESULTDIR="results/$TIMESTAMP"
mkdir -p "$RESULTDIR"

echo "==========================================="
echo "  TD6 Regression Suite — Network Hardening"
echo "  Timestamp: $TIMESTAMP"
echo "==========================================="
echo ""

# Make scripts executable
chmod +x R1_firewall.sh R2_tls.sh R3_remote_access.sh R4_detection.sh

# Run all tests
./R1_firewall.sh 2>&1 | tee "$RESULTDIR/R1_firewall.log"
echo ""
./R2_tls.sh 2>&1 | tee "$RESULTDIR/R2_tls.log"
echo ""
./R3_remote_access.sh 2>&1 | tee "$RESULTDIR/R3_remote_access.log"
echo ""
./R4_detection.sh 2>&1 | tee "$RESULTDIR/R4_detection.log"

echo ""
echo "==========================================="
echo "  Results saved in: $RESULTDIR"
echo "==========================================="

# Summary
PASS=$(grep -h "✅ PASS" "$RESULTDIR"/*.log | wc -l)
FAIL=$(grep -h "❌ FAIL" "$RESULTDIR"/*.log | wc -l)
WARN=$(grep -h "⚠️" "$RESULTDIR"/*.log | wc -l)

echo ""
echo "Summary:"
echo "  ✅ PASS: $PASS"
echo "  ❌ FAIL: $FAIL"
echo "  ⚠️  WARN: $WARN"
echo ""

# Save summary
{
    echo "TD6 Regression Summary — $TIMESTAMP"
    echo "  PASS: $PASS"
    echo "  FAIL: $FAIL"
    echo "  WARN: $WARN"
} > "$RESULTDIR/summary.txt"

if [ $FAIL -gt 0 ]; then
    echo "⚠️  Some tests FAILED — review logs above"
    exit 1
else
    echo "✅ All critical tests PASSED"
    exit 0
fi
