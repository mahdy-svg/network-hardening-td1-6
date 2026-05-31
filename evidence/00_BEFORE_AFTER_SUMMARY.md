# TD4 — TLS Audit & Hardening — Before/After Summary

**Target**: srv-web (10.10.20.10) — nginx/1.24.0 + OpenSSL 3.0.13
**Scanner**: testssl.sh 3.3dev from client (10.10.10.10)
**Date**: 2026-04-22

## Comparison Table

| Item | Before (Baseline) | After (Hardened) | Evidence |
|---|---|---|---|
| TLS 1.0 | not offered (OS-blocked) | explicitly disabled in nginx | baseline_scan.log / hardened_scan.log |
| TLS 1.1 | not offered (OS-blocked) | explicitly disabled in nginx | idem |
| TLS 1.2 ciphers | ~30 ciphers incl. CBC, non-PFS | 5 ciphers (ECDHE/DHE + AEAD only) | testssl sections "Testing ciphers per protocol" |
| TLS 1.3 ciphers | 3 (RFC 8446 mandatory) | 3 (unchanged) | idem |
| Weak cipher AES256-SHA (CBC) | accepted | rejected | hardened_scan.log |
| Weak cipher CAMELLIA*-SHA | accepted | rejected | hardened_scan.log |
| Weak cipher ARIA*-GCM | accepted | rejected | hardened_scan.log |
| Cipher order | client-chosen | server-enforced | ssl_prefer_server_ciphers on |
| HSTS | not set | max-age=63072000; includeSubDomains | Test 5 headers |
| X-Frame-Options | missing | DENY | Test 5 headers |
| X-Content-Type-Options | missing | nosniff | Test 5 headers |
| Referrer-Policy | missing | no-referrer | Test 5 headers |
| server_tokens | nginx/1.24.0 (Ubuntu) | nginx | Test 5 headers |
| HTTP→HTTPS redirect | absent | 301 to https | Test 3 |
| TLS vulnerabilities | N/A (baseline had weak ciphers) | 0 vulnerable (Heartbleed/POODLE/BEAST/LOGJAM/DROWN/FREAK/SWEET32/LUCKY13/RC4/CRIME) | hardened_scan Testing vulnerabilities |

## Edge Controls

| Control | Type | Implementation | Test Result |
|---|---|---|---|
| Rate limiting | Traffic control | `limit_req_zone 10r/s burst=5` on /api | HTTP 429 triggered after ~14 rapid requests (Test 4) |
| /admin block | Request filtering | `location /admin { return 403; }` | HTTP 403 (Test 1) |
| SQLi pattern block | Request filtering | regex match on query_string | HTTP 403 on UNION SELECT (Test 2) |

## Certificate

- Type: Self-signed (lab only)
- Algorithm: RSA 2048 + SHA-256
- SubjectAltName: DNS:srv-web.lab.local, DNS:srv-web, IP:10.10.20.10
- Validity: 365 days

## Defense-in-depth discovery

Integration with TD1-2 firewalls required ruleset updates at TWO levels:
1. **gw-fw (nftables)**: added `ip saddr 10.10.10.10 ip daddr 10.10.20.10 tcp dport 443 accept`
2. **srv-web (ufw local)**: `sudo ufw allow 443/tcp`

This confirmed defense-in-depth: HTTPS port was dropped silently until opened at both layers.
