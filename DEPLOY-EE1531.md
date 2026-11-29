# Deploy record — phext.tech front door (EE 1531, 2026-11-29)

Direction: Will, Scroll Town chat, 2026-11-29 — "let's make an entry
portal for phext with high-payoff treasures, like Emise v5 - now Penny
V1"; home: "phext.tech — make it the front door"; go-ahead for work in
this repo: "go ahead, thanks for the check" (10:27 CST), after two
prior attempts stopped at the platform execution-risk gate with zero
changes.

## Declared inputs (closed set, hashed at intake and before install)

| File | SHA-256 | Source |
|---|---|---|
| index.html (repo, @ 27c1515) | baab339f17b70fbc81f9c0687211856eb58652e9e6f3e4dce22f96d5a8d8dcaa | this repo |
| fonts/Penny-v1.woff2 | 863fe150f32d3a69874c325597550d7fb326cb86c6617c964af45d0c3f1606bc | ~/workspace/emise-font/out/Penny-v1.woff2 (Penny V1 rollout) |
| nginx/phext.tech-portal.locations.conf | (in repo @ 27c1515) | this repo — snippet of record |
| /etc/nginx/sites-available/phext.tech (installed, pre-change) | b515eec6c5442d5e4c1c6552cc048da134305844e2e10897de9e2cab08986bb1 | awsbox, copied pristine to ~/portal-stage/phext.tech.vhost.orig |
| modified vhost (staged) | 656be784acc72ffc3fd56490de64dddcb0655700f6f4c4183f06f8f0c9c934be | ~/portal-stage/phext.tech.vhost.new on awsbox |

## Recon (what serves phext.tech, what is preserved)

- DNS (from aletheia-core): phext.tech → 44.248.235.76 (awsbox).
- nginx vhost `phext.tech` proxies everything to the phext-edit service
  (127.0.0.1:8080, /source/phext-lattice, phext-edit.service), except:
  /.well-known/acme-challenge/ and /kgoat/ (static from
  /sites/web/phext.tech), /api/v2/ + = /api/game-login (nova-phox-api,
  127.0.0.1:18942).
- SSO: phext.tech is the SSO host. OIDC discovery is served at
  /.well-known/openid-configuration; the issuer is
  https://edit.phext.io with endpoints /oauth/authorize, /oauth/token,
  /oauth/register (edit.phext.io itself 301-redirects path-preserving
  into phext.tech). Consumers of record: cw-api, enki-api, Nova Fox
  wiki, ravel-sso-gate, nova-phox-api.
- Pre-deploy baseline (from aletheia-core): / → 200 editor shell
  (102,745 B, etag a810b6ec…); openid-configuration → 200;
  /oauth/authorize → 400; /api/auth/ → 403; /api → 401;
  /emise.woff2 → 200 (etag 0b4ddb57…); /kgoat/ → 200;
  /choose-your-own-adventure/ → 200 editor shell; /emise/ → 200.

## The change

A 17-line insertion into the vhost's 443 block, immediately before the
catch-all `location /`: `location = /` and
`location = /fonts/Penny-v1.woff2` serving statically from
/sites/web/phext.tech/portal/. Diff of installed vs modified vhost:
insertion only, zero lines removed or altered. No add_header in the new
locations (would drop server-level HSTS inheritance); the font location
pins `default_type font/woff2` with an empty `types {}` so its
Content-Type does not depend on mime.types vintage.

Gate catch fixed in this deploy: the Phext Notepad treasure linked to
https://edit.phext.io, which 301s to phext.tech — after the front door
moves, that link would loop back to the portal. It now points to
https://phext.tech/choose-your-own-adventure/ (verified: the full
Phext Edit shell, the app's home phext).

## Validation (copied-tree harness on awsbox, as wbic16)

Harness: the shipping 443 block extracted verbatim; only listen ports
(443→18443), cert paths (self-signed harness cert), and the two
letsencrypt include lines swapped — diff-verified, grammar-bearing
lines byte-identical.

- Positive control: `nginx -t` → "syntax is ok / test is successful".
- Negative control: same config with one semicolon dropped from the
  portal snippet → parse failure at the snippet ("unexpected }").
- Functional (harness instance on 18443, real services behind it):
  / → 200, bytes sha256 baab339f… == repo; HSTS header present;
  /fonts/Penny-v1.woff2 → 200, sha256 863fe150… == canonical,
  Content-Type font/woff2; preserved routes all at baseline:
  openid-configuration 200 (issuer JSON intact), /oauth/authorize 400,
  /api/auth/ 403, /api 401, /emise.woff2 200 (etag unchanged),
  /kgoat/ 200, /choose-your-own-adventure/ 200 (editor title),
  /emise/ 200.
- Font: in-tree WOFF2 byte-identical to the canonical Penny V1;
  its GSUB carries exactly 20,099 ligature records incl.
  phext → phext.liga, exocortex → exocortex.liga; HarfBuzz shaping of
  the decompressed in-tree bytes resolves both marquee words and
  threads the specimen (sentence 1: 20 ligature glyphs).

## State at the end of this deploy run

- Pushed: this repo is local-only (no GitHub remote) — commits efe5eaa
  (build), d44690f (Penny V1 swap), 27c1515 (front-door landing).
  Creating wbic16/phext-portal is a noted follow-up for Will.
- Installed: portal tree at /sites/web/phext.tech/portal/ on awsbox,
  hashes verified on-box; vhost package at ~/portal-stage/
  (PORTAL-SUDO.md, phext.tech.vhost.new/.orig, snippet, harness/).
- Serving: NOT YET — the vhost install + nginx reload is Will's sudo
  leg (awsbox grants wbic16 no passwordless sudo), packaged as one
  copyable block with a rollback block in ~/portal-stage/PORTAL-SUDO.md.
  Post-reload outside verification (portal bytes, served-font shaping,
  full preserved-route baseline) runs the moment it lands.
