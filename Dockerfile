# syntax=docker/dockerfile:1
# pgvector — the pgvector project's official image: PostgreSQL
# 19.0 with pgvector 0.8.7 built in by the team that maintains
# pgvector, pinned by tag and amd64 digest below. This template
# is the database alone: one service, no bucket, no backup cron,
# no dump import. The template's own extras (TLS wrapper, init
# script) layer on top; nothing else is added to the database
# image.
#
# DRAFT, built 2026-11-27 on pgvector 0.8.7. pgvector 0.9.0 is
# not released yet (checked 2026-11-27: no 0.9.x tags on Docker
# Hub). The release-day step is a pin swap only: change the
# image tag to 0.9.0-pg19-trixie, replace the digest with the
# 0.9.0 amd64 image digest, update the 0.8.7 version check
# below to 0.9.0, and re-run the live Railway test before
# publishing. Nothing else in this repo needs to change.
#
# The image and init contract are adapted from the sibling
# PostgreSQL 19 + pgvector template
# (AdeelAhmedKhan/postgres-19-starter-railway), which passed
# a live Railway deploy on this base on 2026-11-23. This repo
# is deliberately smaller: no first-boot dump import
# (import with psql over the TCP proxy after deploy instead)
# and no backup service (the sibling repo keeps one as an
# optional add-on). Fewer variables, fewer stops, same database.

FROM pgvector/pgvector:0.8.7-pg19-trixie@sha256:454ef8175fbb888961034dd4fa3a5334a138b277176052d32ab081ddc4d9f722

# openssl and ca-certificates serve the template's own extra:
# TLS certificate generation.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        openssl ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Fail the BUILD, not the deploy, if the stack is not exactly
# what this template promises.
RUN postgres --version | grep -q 'PostgreSQL) 19.0' \
    && grep -q "default_version = '0.8.7'" /usr/share/postgresql/19/extension/vector.control \
    && openssl version > /dev/null

# The official entrypoint runs everything in
# /docker-entrypoint-initdb.d once, at first start on an empty
# data directory. 10-pgvector.sql creates the vector extension
# in the application database (POSTGRES_DB).
COPY initdb.d/10-pgvector.sql /docker-entrypoint-initdb.d/10-pgvector.sql

# The wrapper adds TLS (self-signed certificate, PG_SSL=off
# disables it) and then hands over to the official entrypoint.
# The chmod guards against push routes that drop executable
# bits: a non-executable entrypoint does not start at all.
COPY docker-entrypoint-wrapper.sh /usr/local/bin/docker-entrypoint-wrapper.sh
RUN chmod +x /usr/local/bin/docker-entrypoint-wrapper.sh

ENTRYPOINT ["docker-entrypoint-wrapper.sh"]
CMD ["postgres"]
