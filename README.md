# phext-portal

The entry portal for phext: one self-contained page presenting the
high-payoff treasures — the shipped things a newcomer should find first —
each with a one-line payoff and its link.

Directed by Will, 2026-11-29 (Scroll Town chat): *"let's make an entry
portal for phext with high-payoff treasures, like Emise v5 - now Penny V1"*.

## State

**Built EE 1528; go-live executed EE 1531 (2026-11-29).** Home, per
Will's decision: **the root of phext.tech** — "make it the front door".
The page and font are staged on awsbox at `/sites/web/phext.tech/portal/`
and the vhost change is validated and packaged; the one remaining step
is Will's sudo leg on awsbox (install the vhost locations + reload —
see "Go-live" below). Until he runs it, https://phext.tech/ still serves
the editor shell. No DNS was touched (phext.tech already points at
awsbox); no GitHub repo has been created for this repo yet (follow-up,
noted in the EE 1531 deploy report).

## Tree

- `index.html` — the whole page. Dark, zero external requests, no
  tracking, no login. The only asset is the font, local to this tree.
- `fonts/Penny-v1.woff2` — the specimen font binary: Penny V1, SHA-256
  `863fe150f32d3a69874c325597550d7fb326cb86c6617c964af45d0c3f1606bc`.
- `deploy.sh` — parameterised awsbox deploy + served-bytes verification.
- `README.md` — this file.

## Swap: Penny V1 — DONE (EE 1530, 2026-11-29)

The font was renamed **Penny V1** on 2026-11-29 (formerly Emise v5). The
swap was executed under Will's explicit go-ahead in chat
(2026-11-29 10:27 CST, "go ahead, thanks for the check"):

1. ✅ `Penny-v1.woff2` copied to `fonts/`; `fonts/Emise-v5.woff2` removed
   (v5 remains in git history as the rollback).
2. ✅ `@font-face` src and the font entry's link in `index.html` updated.
3. ✅ File list in `deploy.sh` updated.
4. ✅ Local verification re-run against the in-tree bytes: SHA-256 equal
   to the canonical `~/workspace/emise-font/out/Penny-v1.woff2`; the
   WOFF2's GSUB carries exactly 20,099 ligature records including
   `phext → phext.liga` and `exocortex → exocortex.liga`; HarfBuzz
   shaping of the decompressed in-tree bytes resolves both marquee
   words to their ligature glyphs and threads the specimen sentences
   (sentence 1: 20 ligature glyphs).

## Local verification (what was run at build time)

- Treasure links: each external URL fetched — HTTP 200.
- Font link: served from a local HTTP server rooted at this tree —
  HTTP 200, SHA-256 equal to the rollout record's v5 WOFF2 hash.
- Specimen: the exact specimen strings shaped with HarfBuzz against the
  shipped font — `phext` and `exocortex` resolve to their ligature
  glyphs; the specimen sentences thread word by word.
- Structure: parsed the HTML — six treasure entries, one `@font-face`,
  zero external resource references (anchors to the treasures aside).

## Go-live at phext.tech (EE 1531) — how it works

phext.tech is served by nginx on awsbox proxying to the phext-edit
service (127.0.0.1:8080) — the editor, the phext pages, and the SSO
broker surface (issuer https://edit.phext.io, endpoints under
/oauth/* and /api/auth/). The portal changes exactly two routes via
two exact-match nginx locations in the phext.tech vhost, inserted
before the catch-all `location /`:

- `location = /` → serves `index.html` statically from
  `/sites/web/phext.tech/portal/`
- `location = /fonts/Penny-v1.woff2` → serves the specimen font

Snippet of record: `nginx/phext.tech-portal.locations.conf` in this
repo. Everything else — editor, SSO, APIs, /kgoat/, ACME — keeps its
existing route. One page fix rode along: the Phext Notepad treasure
now links to `https://phext.tech/choose-your-own-adventure/` (the
editor's home phext), because edit.phext.io 301-redirects to
phext.tech — the old link would have looped back to the portal itself.

Steps:

1. ✅ EE stamp bumped to the deployment epoch (EE 1531); committed.
2. ✅ Files staged: `PORTAL_DIR=/sites/web/phext.tech/portal
   PORTAL_URL=https://phext.tech/ ./deploy.sh` (rsync leg; its
   served-bytes check passes only after step 3 activates the routes).
3. ⏳ **Will's sudo leg** (packaged on awsbox in `~/portal-stage/`):
   back up the vhost, install `phext.tech.vhost.new`, `nginx -t`,
   reload. Rollback block sits beside it in the same package.
4. After the reload: outside read-back from aletheia-core — portal
   bytes + font hash match the repo, specimen shapes against the
   served font, and every preserved route re-probed against its
   pre-deploy baseline.
5. ✅/⏳ Register the landing (tasks.phext / artifacts.phext) per house
   discipline — done at staging time with the pending-sudo state
   recorded; the live flip is verified in the deploy report.
