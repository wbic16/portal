# phext-portal

The entry portal for phext: one self-contained page presenting the
high-payoff treasures — the shipped things a newcomer should find first —
each with a one-line payoff and its link.

Directed by Will, 2026-11-29 (Scroll Town chat): *"let's make an entry
portal for phext with high-payoff treasures, like Emise v5 - now Penny V1"*.

## State

**Built and verified locally at EE 1528 (2026-11-29). NOT LIVE.** The
portal's home (domain/path) is Will's decision, pending. Nothing here has
been deployed; no DNS has been touched; no GitHub repo has been created.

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

## Go-live, once Will names the home

1. Decide the home (domain or path on an existing domain).
2. If a new subdomain: Will updates DNS (his standing flow — assume the
   record is handled once he names it).
3. Bump the EE stamp in `index.html` to the deployment epoch; commit.
4. On awsbox: create the site directory and any server config the home
   needs (the sudo leg is Will's — awsbox grants wbic16 no passwordless
   sudo). Pre-stage and validate config before install, per the awsbox
   publishing discipline.
5. Run `PORTAL_DIR=<dir> PORTAL_URL=<base-url> ./deploy.sh` — it copies
   the tree and verifies served bytes by SHA-256 for every file.
6. Read back the live page from outside: 200, specimen rendering in
   Penny V1, all six treasures present.
7. Register the landing (tasks.phext / artifacts.phext) per house
   discipline.
