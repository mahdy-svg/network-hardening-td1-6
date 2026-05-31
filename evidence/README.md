# TD5 Network Hardening — SSH + IPsec VPN Site-to-Site

**Étudiant :** Labu
**Cursus :** ESILV 4A, IoT & Cybersecurity (Startup track)
**Date :** 23 avril 2026
**Lab :** VirtualBox, 4 VMs Ubuntu 24.04 LTS (kernel 6.8.0)

---

## 1. Objectif

Mettre en place deux contrôles de sécurité réseau sur une topologie multi-sites :

1. **SSH hardening** sur un serveur applicatif (srv-web) : authentification par clé uniquement, root désactivé, restriction utilisateur, journalisation verbose.
2. **Tunnel IPsec site-to-site** (IKEv2/PSK) entre deux gateways (gw-fw et sensor-id) pour chiffrer le trafic inter-sites sur le segment WAN.

## 2. Topologie
cat > ~/td5_evidence/README.md <<'EOF'
# TD5 Network Hardening — SSH + IPsec VPN Site-to-Site

**Étudiant :** Labu
**Cursus :** ESILV 4A, IoT & Cybersecurity (Startup track)
**Date :** 23 avril 2026
**Lab :** VirtualBox, 4 VMs Ubuntu 24.04 LTS (kernel 6.8.0)

---

## 1. Objectif

Mettre en place deux contrôles de sécurité réseau sur une topologie multi-sites :

1. **SSH hardening** sur un serveur applicatif (srv-web) : authentification par clé uniquement, root désactivé, restriction utilisateur, journalisation verbose.
2. **Tunnel IPsec site-to-site** (IKEv2/PSK) entre deux gateways (gw-fw et sensor-id) pour chiffrer le trafic inter-sites sur le segment WAN.

## 2. Topologie### Attributions IP

| Hôte        | Interface | Adresse       | Rôle                      |
|-------------|-----------|---------------|---------------------------|
| gw-fw       | enp0s3    | 10.10.10.1    | LAN Site A                |
| gw-fw       | enp0s9    | 10.10.99.1    | WAN NH                    |
| siteA-client| enp0s3    | 10.10.10.10   | Poste client Site A       |
| sensor-id   | enp0s3    | 10.10.20.50   | DMZ Site B                |
| sensor-id   | enp0s9    | 10.10.99.2    | WAN NH                    |
| srv-web     | enp0s3    | 10.10.20.10   | Serveur applicatif SiteB  |

## 3. Phase 2 — SSH Hardening (srv-web)

**Cible :** `srv-web` (10.10.20.10), utilisateur `serveurmahdy`

**Overrides appliqués** (`/etc/ssh/sshd_config.d/10-td5-hardening.conf`) :
- `PasswordAuthentication no` — pas de mot de passe
- `KbdInteractiveAuthentication no` — pas de 2FA interactif fallback
- `PermitRootLogin no` — root login interdit
- `PubkeyAuthentication yes` — clé publique seule méthode d'auth
- `AllowUsers serveurmahdy` — restriction au compte applicatif
- `MaxAuthTries 3` — limite tentatives
- `LoginGraceTime 30` — fenêtre d'auth réduite
- `LogLevel VERBOSE` — traçabilité renforcée (fingerprints en log)

**Tests validés** (cf. `tests/TEST_CARDS.md` T01–T04) :
- POS-1 : SSH par clé publique avec `serveurmahdy` → succès
- NEG-1 : password auth → `Permission denied (publickey)`
- NEG-2 : root login → `Permission denied`
- NEG-3 : user hors AllowUsers → `Permission denied`

## 4. Phase 3 — IPsec VPN Site-to-Site

**Implémentation :** strongSwan 5.9.13

**Paramètres** :
- Protocol IKE : IKEv2
- Authentication : PSK (identifiants symboliques `@siteA-gw`, `@siteB-gw`)
- IKE proposal : `AES_CBC_256 / HMAC_SHA2_256_128 / PRF_HMAC_SHA2_256 / MODP_2048`
- ESP proposal : `AES_CBC_256 / HMAC_SHA2_256_128`
- Traffic selectors : `10.10.10.0/24 === 10.10.20.0/24`
- DPD : 30s
- Rekey : IKE_SA toutes les 60 min, CHILD_SA toutes les 30 min

**Résultat validé** (cf. `tests/TEST_CARDS.md` T05–T08) :
- IKE_SA ESTABLISHED entre `10.10.99.2[siteB-gw]...10.10.99.1[siteA-gw]`
- CHILD_SA INSTALLED en mode TUNNEL avec SPIs ESP
- Ping 15/15 de `siteA-client` (10.10.10.10) vers `srv-web` (10.10.20.10), RTT ~13 ms
- Trafic WAN `enp0s9` visible uniquement en ESP (AES-256), contenu opaque
- Route LAN Site A persistante sur srv-web via netplan (`10.10.10.0/24 via 10.10.20.50`)

## 5. Structure de l'evidencetd5_evidence/
├── README.md                          # ce fichier
├── phase2/
│   ├── config/                        # sshd_config.d override
│   └── evidence/                      # ssh_tests.txt, authlog_excerpt.txt
├── phase3/
│   ├── config/                        # ipsec.conf SiteA+SiteB, ipsec.secrets.redacted
│   └── evidence/                      # ipsec_status_*, tunnel_ping.txt, esp_capture.pcap
├── tests/
│   └── TEST_CARDS.md                  # 8 cartes de test (4 SSH, 4 IPsec)
└── appendix/
└── failure_modes.md               # problèmes rencontrés + solutions
## 6. Reproduction rapide

1. Provisionner 4 VMs Ubuntu 24.04 et câbler selon la topologie ci-dessus.
2. Activer IP forwarding persistant sur gw-fw et sensor-id (`/etc/sysctl.d/10-ip-forward.conf`).
3. Sur srv-web, ajouter la route `10.10.10.0/24 via 10.10.20.50` dans netplan.
4. Sur gw-fw et sensor-id, installer strongSwan, déposer `phase3/config/ipsec_siteA.conf` et `phase3/config/ipsec_siteB.conf`, puis un `/etc/ipsec.secrets` commun avec PSK et `chmod 600`.
5. Ouvrir UFW pour UDP 500/4500 et ESP sur les interfaces WAN.
6. `sudo ipsec restart` sur les deux gateways.
7. `sudo ipsec up site-to-site` depuis une des gateways.
8. Valider : `sudo ipsec statusall` → ESTABLISHED + INSTALLED, puis `ping -c 5 10.10.20.10` depuis siteA-client.

## 7. Limitations et travaux futurs

- PSK : à remplacer en production par authentification par certificat X.509 (strongSwan gère `authby=pubkey` nativement).
- Pas de NAT-T testé : les gateways ont des IPs publiques fictives directement routables.
- Scope du tunnel volontairement restreint (LAN↔DMZ) ; les flux de management et de télémétrie passent hors tunnel.
