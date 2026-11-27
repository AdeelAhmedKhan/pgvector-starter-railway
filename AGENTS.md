# AGENTS.md — working in this repo

Read this before changing anything. This is a bare database
template, not an app. Keep it minimal, pinned, and honest.

## The gap this template is for

The sibling PostgreSQL 19 + pgvector template is the full
PostgreSQL 19 story: the database plus an optional dump
import and a backup add-on. This template is the minimal
sibling for users who only need pgvector: one service, the
database alone, zero input at deploy. The nearest
incumbents are versioned older: Brody's pgvector template
runs pgvector on PostgreSQL 18, and ProCode's
pgvector-pg17 floats its image with no pin. This template
wins on the exact version (PostgreSQL 19.0, pgvector 0.8.7),
a digest pin, and TLS on by default. It is a draft until
pgvector 0.9.0 lands; see the release-day step below.

## Stack (pinned — do not bump majors casually)

- PostgreSQL **19.0** + **pgvector 0.8.7**. Base is the
  pgvector project's official image,
  `pgvector/pgvector:0.8.7-pg19-trixie`, pinned by tag and
  amd64 digest
  (sha256:454ef8175fbb888961034dd4fa3a5334a138b277176052d32ab081ddc4d9f722):
  PostgreSQL 19.0 with pgvector 0.8.7 built in by the
  pgvector team. The amd64 image digest was verified live
  against the Docker Hub registry on 2026-11-27 and matches
  the pin exactly. (The manifest-list digest differs, as
  expected: it is the digest of the list, not of the amd64
  image this template pins.)
- No app code, no driver, no framework lives here. The code
  is the init file in `initdb.d/` and the TLS entrypoint
  wrapper. Both are adapted from the sibling PostgreSQL 19 +
  pgvector template, which proved them on a live Railway
  deploy on 2026-11-23; the only changes are the log prefix
  and the certificate subject in the wrapper. Deliberately
  NOT included, unlike the sibling: first-boot dump import
  (import with psql over the TCP proxy after deploy) and any
  backup service (the sibling repo keeps one as an optional
  add-on). Fewer variables, fewer stops, same database.
- Volume: `/var/lib/postgresql`. Since PostgreSQL 18 the
  official image keeps data in a major-version subdirectory
  (`19/docker`) under that mount. NEVER mount the volume at
  the old `/var/lib/postgresql/data` path with the official
  image: its entrypoint detects the stale layout and refuses
  to start (live test failure on the sibling template,
  2026-11-20).

## The one rule that matters

**Never fake a capability.** A health check that cannot reach
the database is a failure, even if the process is running.
A test that did not run is "not tested", not a pass. A live
Railway deploy that has not happened is "untested", not
"proven". Say exactly which of these is true in the README
and in every test report.

**Never ship a release candidate.** This repo is a draft on
pgvector 0.8.7; the 0.9.0 step below is the release, not an
RC. Do not publish this template on the 0.8.7 pin as if it
were the 0.9.0 release.

## Layout

- `README.md` — template description, exact Composer settings,
  variables, connection string, honest scope.
- `railway/railway-template.json` — transcription of the exact
  Template Composer settings for publishing. Railway does NOT
  read this file automatically; it exists so the published
  template can be reviewed and reproduced exactly.
- `.env.example` — variable names only, placeholders only.
  Never put a real password here, in tests, or in example
  files.
- `docker-entrypoint-wrapper.sh` — generates the self-signed
  TLS certificate on first start and starts the server with
  `ssl=on`, then execs the official entrypoint.
- `initdb.d/10-pgvector.sql` — creates the vector extension
  at first start.

## Release-day step: pgvector 0.9.0

1. Check Docker Hub for `0.9.0-pg19-trixie` (or the 0.9.0
   tag the pgvector project ships for PostgreSQL 19) and
   read its amd64 image digest from the registry.
2. In the Dockerfile, swap the tag and digest, and update
   the `0.8.7` version check to `0.9.0`.
3. Update the version numbers in the README and in
   `railway/railway-template.json`.
4. Run a fresh zero-input live Railway deploy: confirm
   PostgreSQL 19, the `vector` extension at 0.9.0, a TLS 1.3
   session over `sslmode=require`, and a nearest-neighbour
   query returning the correct ordering. Delete the test
   project afterwards and verify it is gone in a fresh
   dashboard view.
5. Only then publish, and list what is still untested
   (first-day cost) on the template page and in the README.

## Publishing gate (from the railway_template_publishing skill)

1. Local parity test passes, with full command responses
   read — or, if no local run is possible, the live Railway
   deploy in the release-day step passes first.
2. Secret scan of the whole folder passes (no real passwords,
   keys, or tokens, including tests and example files).
3. Publish only then, and list what is still untested on the
   template page and in the README.
4. Never report a pass you did not see, and re-run the test
   yourself after any builder finishes before reporting it.
5. Do NOT push, deploy, or publish from this repo. Pushing to
   GitHub, publishing or updating the Railway template, and
   test deployments are separate, human-approved steps.
