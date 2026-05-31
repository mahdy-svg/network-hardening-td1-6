# Executive Summary — Network Hardening Project

**Étudiant :** Labu  
**Date :** 24 avril 2026

## Objectif
Sécuriser une infrastructure 4 VMs via hardening multi-couches.

## Top 3 Risques Identifiés
1. Lateral movement (pas de segmentation)
2. Credential stuffing (SSH password)
3. Man-in-the-middle (trafic inter-sites en clair)

## 5 Contrôles Implémentés
1. Firewall default-deny (nftables) — Policy drop, whitelist explicite
2. TLS 1.2/1.3 only (nginx) — 0 vulns testssl.sh, 100% forward secrecy
3. SSH key-only (OpenSSH) — Password/root disabled, ED25519
4. IDS port scan (Suricata) — 7 règles, tuning -95% bruit
5. VPN AES-256 (strongSwan IKEv2) — Tunnel LAN↔DMZ

## Résultats
- 10 claims validées
- 0 vulnérabilités TLS
- Tunnel IPsec ESTABLISHED
- Regression suite <2 min, 7/8 PASS

## Finding
R1.1 FAIL détecté par la regression suite : HTTPS inter-zones bloqué malgré config nftables correcte. Investigation Day 30. **Ce finding valide l'utilité de la suite automatisée.**

## Risques Résiduels
- Pas de MFA SSH (Medium) — Day 30
- PSK VPN (Medium) — Day 60 (migration X.509)
- Pas de SIEM (Low) — Day 60

## Prochaines Étapes
- **30j** : Fix R1.1, rotation PSK, MFA SSH, backups
- **60j** : X.509 certs, SIEM ELK, WAF ModSecurity
- **90j** : IaC Terraform, CI/CD regression, audit

## Conclusion
Architecture hardenée, preuves reproductibles, regression suite opérationnelle. Base solide pour production après fix R1.1.
