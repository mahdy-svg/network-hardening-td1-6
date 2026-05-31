# TD5 Test Cards

Format : chaque carte liste un claim de sécurité, la procédure de test (positive + negative quand applicable) et l'evidence associée.

---

## TD5-T01 — SSH refuse l'authentification par mot de passe

**Claim :** Le serveur srv-web n'accepte aucune connexion SSH par mot de passe, même pour un compte valide.

**Positive :**
ssh -i ~/.ssh/td5_siteB serveurmahdy@10.10.20.10
→ session ouverte

**Negative :**
ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password serveurmahdy@10.10.20.10
→ Permission denied (publickey)

**Evidence :** `phase2/evidence/ssh_tests.txt`

---

## TD5-T02 — Root login désactivé

**Claim :** Aucune connexion SSH directe en root n'est possible, même avec la bonne clé.

**Negative :**
ssh -i ~/.ssh/td5_siteB root@10.10.20.10
→ Permission denied

**Evidence :** `phase2/evidence/ssh_tests.txt`, extraits auth.log dans `phase2/evidence/authlog_excerpt.txt`

---

## TD5-T03 — AllowUsers restrictif

**Claim :** Seul `serveurmahdy` peut ouvrir une session SSH, les autres comptes (même avec clé valide) sont refusés.

**Negative :**
ssh -i ~/.ssh/td5_siteB mahdyclients@10.10.20.10
→ Permission denied

**Evidence :** `phase2/evidence/ssh_tests.txt`

---

## TD5-T04 — Journalisation SSH verbose

**Claim :** `/var/log/auth.log` enregistre les tentatives (accept + deny) avec fingerprint de la clé utilisée (LogLevel VERBOSE).

**Méthode :** inspection de auth.log après les tests T01–T03.

**Evidence :** `phase2/evidence/authlog_excerpt.txt` — on y voit `Accepted publickey for serveurmahdy ... ED25519 SHA256:...` et `Failed password for invalid user root`.

---

## TD5-T05 — Tunnel IKEv2 s'établit

**Claim :** Après configuration, `ipsec statusall` rapporte une IKE_SA `ESTABLISHED` et une CHILD_SA `INSTALLED` en mode TUNNEL.

**Positive (sur sensor-id) :**
sudo ipsec up site-to-site
sudo ipsec statusall

Sortie attendue :
site-to-site[N]: ESTABLISHED ... 10.10.99.2[siteB-gw]...10.10.99.1[siteA-gw]
site-to-site{N}: INSTALLED, TUNNEL, reqid 1, ESP SPIs: ...
site-to-site{N}: 10.10.20.0/24 === 10.10.10.0/24

**Evidence :** `phase3/evidence/ipsec_status_siteA.txt`, `phase3/evidence/ipsec_status_siteB.txt`

---

## TD5-T06 — Trafic applicatif traverse le tunnel

**Claim :** Un ping entre `siteA-client` (10.10.10.10) et `srv-web` (10.10.20.10) réussit à 100 % et emprunte le tunnel.

**Positive (depuis siteA-client) :**
ping -c 15 10.10.20.10
→ 15 packets transmitted, 15 received, 0% packet loss

**Evidence :** `phase3/evidence/tunnel_ping.txt` (15/15 succès, RTT ~13 ms).

---

## TD5-T07 — Tunnel scopé LAN↔DMZ

**Claim :** La configuration limite les traffic selectors aux préfixes `10.10.10.0/24` côté Site A et `10.10.20.0/24` côté Site B ; aucun autre trafic n'est encapsulé.

**Méthode :** inspection des `leftsubnet` / `rightsubnet` dans les fichiers ipsec.conf + vérification de la CHILD_SA dans statusall.

**Evidence :** `phase3/config/ipsec_siteA.conf`, `phase3/config/ipsec_siteB.conf`, lignes `TS 10.10.10.0/24 === 10.10.20.0/24` dans `ipsec_status_*.txt`.

---

## TD5-T08 — Trafic visible en ESP sur le WAN

**Claim :** Sur l'interface WAN (`enp0s9`) entre les deux gateways, les paquets applicatifs apparaissent uniquement sous forme de paquets ESP chiffrés (protocole 50), jamais en ICMP/HTTP lisibles.

**Positive (sur sensor-id pendant un ping client→srv-web) :**
sudo tcpdump -i enp0s9 -nn -w ~/esp_capture.pcap -c 30 'proto 50 or udp port 500 or udp port 4500'

Extrait attendu :
IP 10.10.99.1 > 10.10.99.2: ESP(spi=0xc33f45c2, seq=0x...), length 136
IP 10.10.99.2 > 10.10.99.1: ESP(spi=0xcc51691f, seq=0x...), length 136

**Evidence :** `phase3/evidence/esp_capture.pcap` (30 paquets ESP, SPIs matchent ceux de statusall).
