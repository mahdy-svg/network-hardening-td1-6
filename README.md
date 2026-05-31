# Network Hardening — Final Evidence Pack

**Étudiant :** Labu  
**Date :** 24 avril 2026

## Structure
final-hardening-pack/
├── README.md
├── Claims_Table.md
├── Executive_Summary.md
├── 30_60_90_Plan.md
├── TD6_Final_Report.md
├── regression/
│   ├── run_all.sh
│   ├── R1_firewall.sh, R2_tls.sh, R3_remote_access.sh, R4_detection.sh
│   └── results/20260424_112547/
└── evidence/

## Reproduire les tests
cd regression/
./run_all.sh
Durée : <2 min — Résultat attendu : 7/8 PASS, 1/8 FAIL (finding R1.1)

## Par où commencer

1. Executive_Summary.md (overview 2 min)
2. Claims_Table.md (10 contrôles)
3. TD6_Final_Report.md (détail technique + finding R1.1)
4. regression/run_all.sh (validation live)
5. 30_60_90_Plan.md (roadmap)
