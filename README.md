# pgvector — Railway Template

PostgreSQL **19.0** with **pgvector 0.8.7** preinstalled, on
the pgvector project's official image: PostgreSQL 19.0 with
pgvector built in by the team that maintains pgvector. One
service, the database alone. No bucket, no backup cron, no
app code. Ready to deploy on Railway with zero input.

## What you get

- PostgreSQL 19.0 with pgvector 0.8.7, on the pgvector project's image, pinned by tag and digest in the Dockerfile
- pgvector 0.8.7 installed, with `CREATE EXTENSION vector`
  already run in your application database
- SCRAM-SHA-256 password authentication; the password is
  generated at deploy time from a URL-safe alphabet, because
  it is embedded in the connection strings
- TLS on by default: the server generates a self-signed
  certificate on first start (kept on the volume, so it
  survives restarts, and valid for 3,650 days, so there is
  no renewal step) and accepts encrypted connections with
  `sslmode=require`. Set `PG_SSL=off` to disable it. Plain
  connections keep working either way.
- A persistent volume at `/var/lib/postgresql` (the image keeps data in its versioned subdirectory, `19/docker`)
- The standard Postgres variable contract: `POSTGRES_USER`,
  `POSTGRES_PASSWORD`, `POSTGRES_DB`, plus `DATABASE_URL`
  and `DATABASE_PUBLIC_URL`

## Variables

| Variable | Value |
| --- | --- |
| `POSTGRES_USER` | `postgres` unless you change it |
| `POSTGRES_PASSWORD` | Generated at deploy time by the template |
| `POSTGRES_DB` | `railway` unless you change it |
| `PG_SSL` | `on` by default; `off` disables TLS |

Connect from another service in the same project with the
reference variable `DATABASE_URL` (the same value is also
exposed as `PGURL`). From outside Railway, use
`DATABASE_PUBLIC_URL`, which routes through the TCP proxy
the template enables on port 5432. For an encrypted
connection add `?sslmode=require` to the connection string;
the certificate is self-signed, so `sslmode=verify-full`
cannot validate it. Clients set to verify-full by default
(some drivers, including Prisma without parameters and
psycopg) should use `sslmode=require`, or set `PG_SSL=off`
if TLS is not needed.

The vector extension is already created in your database,
so you can go straight to work:

```sql
CREATE TABLE items (id bigserial PRIMARY KEY, embedding vector(3));
INSERT INTO items (embedding) VALUES ('[1,2,3]'), ('[4,5,6]');
SELECT * FROM items ORDER BY embedding <=> '[3,1,2]' LIMIT 5;
```

What runs in your project: one service, the database, with
its persistent volume. Nothing else runs unless you add it.

## How this differs from the PostgreSQL 19 + pgvector template

That template is the full PostgreSQL 19 story: the same
database and the same TLS wrapper, plus an optional
first-boot dump import and a scheduled-backup add-on kept in
its repo. This template is the minimal sibling for users who
only need pgvector: no dump import variables, no backup
service, nothing to answer at deploy time. To import a dump,
connect with `psql` over `DATABASE_PUBLIC_URL` after deploy
and run it yourself. For scheduled backups, deploy the
backup add-on from the sibling repo
(`AdeelAhmedKhan/postgres-19-starter-railway`,
`services/backup/`) alongside this database.

## Honest scope

- Single node. No replication, high availability, or failover.
- No backups in this template. A volume keeps your data across
  redeploys, but it is not a backup: a deleted volume is gone.
- TLS uses a self-signed certificate, the same trade Railway's
  own SSL Postgres image makes. It encrypts traffic; it does
  not prove the server's identity to a verifying client.
- No major-version auto upgrade. Moving to a future major
  version is a dump and restore.
- Patch releases (19.1 and later) arrive when the version pins
  in the Dockerfile are bumped, not silently. Watch the repo.

## Release-day step: pgvector 0.9.0

This is a DRAFT, built 2026-11-27 on pgvector 0.8.7 because
0.9.0 is not released yet (checked 2026-11-27: no 0.9.x tags
on Docker Hub). When 0.9.0 lands, the release-day step is a
pin swap only:

1. In the Dockerfile, change the image tag to
   `0.9.0-pg19-trixie` and replace the digest with the
   0.9.0 amd64 image digest from the Docker Hub registry.
2. Update the `0.8.7` version check in the Dockerfile to
   `0.9.0`, and the version numbers in this README.
3. Run a fresh zero-input live Railway deploy: confirm
   PostgreSQL 19, the `vector` extension at 0.9.0, a TLS 1.3
   session over `sslmode=require`, and a nearest-neighbour
   query returning the correct ordering. Then publish.

## Verification

**Nothing in this repo has been verified yet.** The Dockerfile
has never been built (there is no Docker on the build VM),
no local parity test has run, and no live Railway deploy has
happened. The base image digest was verified live against the
Docker Hub registry on 2026-11-27 (amd64 image digest matches
the pinned digest exactly), and the Dockerfile, TLS wrapper,
and init script are adapted from the sibling PostgreSQL 19 +
pgvector template, which passed a live Railway deploy on this
same base on 2026-11-23. That is evidence about the parts,
not a pass for this template. The first real proof is the
live deploy in the release-day step above.

## Monthly patch watch

PostgreSQL and pgvector ship patches regularly. The digest
pins are bumped at each patch release, with a fresh live
test before the new pin is published. The template page
states the exact version; if a patch lands and this
template still shows the old one, that is a bug, not a plan.
The watch that tracks pgvector 0.9.0 also tracks PostgreSQL
19.1.
