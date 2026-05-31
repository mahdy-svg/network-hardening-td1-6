Claims Table — Network Hardening (TD1-5)
Étudiant : Mahdy
Date : 20 avril 2026
Projet : Network Hardening — Evidence Pack

Claim IDContrôle (1 phrase)Config locationTest commandPreuve fichierStatutC1Firewall bloque tout par défaut sauf whitelist/etc/nftables.conf (gw-fw)nc -zv 10.10.20.10 3306R1_firewall.log → Connection refused✅C2TLS 1.0 et 1.1 sont désactivés sur nginx/etc/nginx/sites-available/defaultopenssl s_client -connect 10.10.20.10:443 -tls1R2_tls.log → Handshake failure✅C3SSH n'accepte que les clés (password désactivé)/etc/ssh/sshd_config.d/10-td5-hardening.confssh -o PubkeyAuthentication=no serveurmahdy@10.10.20.10R3_remote_access.log → Permission denied (publickey)✅C4IDS détecte les port scans TCP SYN/etc/suricata/rules/local.rules sid:9000003nmap -sS -p 1-10 10.10.20.10R4_detection.log → Alert sid:9000003✅C5Tunnel IPsec site-to-site opérationnel (AES-256)/etc/ipsec.conf (gw-fw + sensor-id)sudo ipsec statusalltd5_evidence/ipsec_statusall.txt → ESTABLISHED + INSTALLED✅C6HTTPS utilise forward secrecy (ECDHE only)/etc/nginx/sites-available/default (ssl_ciphers)testssl.sh --fs 10.10.20.10td4_evidence/testssl_fs.html → 100% FS✅C7SSH root login est désactivé/etc/ssh/sshd_config.d/10-td5-hardening.conf (PermitRootLogin no)ssh root@10.10.20.10td5_evidence/ssh_root_denied.txt → Permission denied✅C8Rate limiting actif sur endpoint /api/etc/nginx/sites-available/default (limit_req zone)Burst 30 curl vers /api en 1std4_evidence/rate_limit_429.log → HTTP 429✅C9IDS détecte accès non autorisé /admin/etc/suricata/rules/local.rules sid:9000001curl http://10.10.20.10/admintd3_evidence/fast.log → Alert sid:9000001✅C10Tunnel IPsec scopé LAN↔DMZ uniquement/etc/ipsec.conf (leftsubnet/rightsubnet)Review config grep subnet /etc/ipsec.conftd5_evidence/ipsec_conf.txt → 10.10.10.0/24 ↔ 10.10.20.0/24✅

Synthèse

Total claims : 10
Validées avec preuves : 10/10 (100%)
Reproductibles via regression suite : 4/10 (R1-R4)
Preuves archivées dans : evidence/td3_suricata/, evidence/td4_tls/, evidence/td5_ssh_ipsec/

Méthodologie
Chaque claim suit le schéma Contrôle → Config → Test → Preuve :

Contrôle : Ce qui est sécurisé (en 1 phrase)
Config : Fichier exact sur la VM concernée
Test : Commande reproductible pour valider
Preuve : Fichier de sortie capturé

La regression suite (regression/run_all.sh) exécute les tests critiques C1-C4 en moins de 2 minutes.
