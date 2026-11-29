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
- `fonts/Emise-v5.woff2` — the specimen font binary: Emise v5, SHA-256
  `3cf1b6d9b00884c91a3785ff1bafefa215df50a379d53d0e77e940a7977b4b58`.
- `deploy.sh` — parameterised awsbox deploy + served-bytes verification.
- `README.md` — this file.

## Pending swap: Penny V1

The font's display name is **Penny V1** (renamed 2026-11-29); the renamed
binary `Penny-v1.woff2` had not landed in `~/workspace/emise-font/out/`
when this page was built, so the tree carries the v5 binary under its
honest name. When the rename lands:

1. Copy `Penny-v1.woff2` to `fonts/`, remove `fonts/Emise-v5.woff2`.
2. Update the `@font-face` src and the font entry's link in `index.html`.
3. Update the file list in `deploy.sh`.
4. Re-run the local verification (below) and commit.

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
