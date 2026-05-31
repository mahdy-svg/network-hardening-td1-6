# TD6 — Final Integration Report

**Étudiant :** Labu  
**Formation :** ESILV 4A, IoT & Cybersécurité  
**Date :** 24 avril 2026

## 1. Objectif TD6
Consolider les contrôles TD1-5 en evidence pack reproductible.

## 2. Architecture

### Infrastructure
4 VMs Ubuntu 24.04 (VirtualBox), 3 zones :
- **NH-LAN** : 10.10.10.0/24
- **NH-DMZ** : 10.10.20.0/24
- **NH-WAN** : 10.10.99.0/24

### VMs
| VM | Rôle | IPs |
|---|---|---|
| client | Poste utilisateur | 10.10.10.10 |
| gw-fw | Firewall + VPN | .10.1 / .20.1 / .99.1 |
| srv-web | nginx HTTPS | 10.10.20.10 |
| sensor-id | Suricata IDS | .20.50 / .99.2 |

## 3. Controls Summary

| TD | Contrôle | Outil | Validation |
|---|---|---|---|
| TD2 | Firewall default deny | nftables | MySQL bloqué ✅ |
| TD3 | IDS port scan | Suricata sid:9000003 | Alerte sur nmap ✅ |
| TD3 | IDS /admin | sid:9000001 | Alerte sur curl ✅ |
| TD4 | TLS 1.0/1.1 off | nginx | testssl.sh 0 vulns ✅ |
| TD4 | Rate limit /api | nginx limit_req | HTTP 429 ✅ |
| TD4 | Forward secrecy | ECDHE | 100% FS ✅ |
| TD5 | SSH key-only | OpenSSH ED25519 | Password denied ✅ |
| TD5 | SSH no root | PermitRootLogin no | Denied ✅ |
| TD5 | VPN IPsec | strongSwan IKEv2 | ESTABLISHED ✅ |
| TD5 | VPN scopé | leftsubnet/rightsubnet | Config OK ✅ |

## 4. Claims Table
Voir `Claims_Table.md`. 10 claims validées.

## 5. Regression Suite

### Scripts
- R1_firewall.sh — Firewall default deny
- R2_tls.sh — TLS legacy disabled
- R3_remote_access.sh — SSH key-only
- R4_detection.sh — IDS port scan alert

### Exécution
cd ~/final-hardening-pack/regression
./run_all.sh
Durée : <2 min

### Résultats (20260424_112547)
| Test | Statut |
|---|---|
| R1.1 HTTPS allowed | ❌ FAIL (finding) |
| R1.2 MySQL blocked | ✅ PASS |
| R2.1 TLS 1.0 rejected | ✅ PASS |
| R2.2 TLS 1.2 accepted | ✅ PASS |
| R3.1 SSH password denied | ✅ PASS |
| R3.2 SSH key works | ✅ PASS |
| R4.1 Port scan sent | ✅ PASS |
| R4.2 IDS alert | ✅ PASS |

**Synthèse : 7/8 PASS**

## 6. Finding R1.1 — Détecté par Regression Suite

### Description
`curl https://10.10.20.10` depuis client → HTTP 000 (timeout TCP 443), alors que :
- nginx OK (curl localhost → 200)
- Port 443 LISTEN
- UFW srv-web autorise 443
- Règle nftables accept présente
- ct state established,related accept
- IP forwarding ON
- Routage OK
- Ping ICMP OK

### Diagnostic effectué
1. Identification doublon `table inet filter` (chargée 2x) — fix via flush + reload
2. Fichier `/etc/nftables.conf` nettoyé (une seule définition)
3. Post-fix : TCP 443 toujours timeout, MySQL toujours bloqué correctement

### Hypothèses restantes
- Règle de retour manquante (ephemeral ports srv-web → client)
- Problème interface VirtualBox host-only
- Interaction systemd nftables + règles à chaud

### Impact
- Fonctionnel : HTTPS inter-zones bloqué
- Sécurité : aucun (blocage excessif, pas permissif)

### Plan
Investigation Day 30 : `nft monitor trace` + revue chaîne ct state.

### Valeur pédagogique
**La regression suite a détecté une régression réelle.** Sans ce test, le bug passait inaperçu. C'est exactement le rôle d'une suite automatisée.

## 7. Residual Risks

| Risque | Impact | Plan |
|---|---|---|
| R1.1 forwarding | Low | Fix Day 30 |
| Pas MFA SSH | Medium | Day 30 |
| PSK VPN | Medium | Day 60 X.509 |
| Pas SIEM | Low | Day 60 ELK |

## 8. Next Steps
Voir `30_60_90_Plan.md`.

## 9. Conclusion
- 10 claims validées
- Regression suite <2 min, intégrable CI/CD
- 1 finding documenté = preuve que la suite fonctionne
- Base solide pour production après fix R1.1

La démarche **Controls → Claims → Evidence → Regression** est transposable à toute infra réseau.

## Annexes
- A : Claims_Table.md
- B : regression/results/*.log
- C : evidence/ (TD3-5 archives)
- D : Executive_Summary.md
- E : 30_60_90_Plan.md
