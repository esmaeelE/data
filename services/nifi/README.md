# Apache NiFi (Docker, dev)

Local development NiFi setup using Docker Compose.

## What this provides

- **NiFi image:** `apache/nifi:latest`
- **UI:** `http://localhost:8080` (configurable via `.env`)
- **Mode:** HTTP / no SSL (development only)

## Quick start

From this directory:

```bash
cp .env.example .env   # optional: adjust NIFI_WEB_PORT
tar xvf conf.tar.gz
docker compose up -d
```

The compose file mounts `./conf` into `/opt/nifi/nifi-current/conf/`.

## Files

- `compose.yml` — Docker Compose service definition (supports `${NIFI_WEB_PORT:-8080}`).
- `.env.example` — local environment template.
- `conf.tar.gz` — baseline NiFi configuration/archive (extract to create `./conf`).
- `reference/nifi.properties` — **redacted reference copy** only; not mounted by `compose.yml`.

## Notes

- This is for **local development only**. Do not expose it to untrusted networks.
- The extracted `conf/` directory contains runtime/configuration artifacts (including dev keystores) and is ignored by the repo `.gitignore`.
- Flow/content/provenance/state data lives **outside** `conf/` (in image-declared volumes under `/opt/nifi/nifi-current/`), so it is ephemeral; `make down-nifi` runs `down -v` to reclaim those anonymous volumes.
- If port `8080` is already in use (e.g., by Airflow), set `NIFI_WEB_PORT=8081` in `.env`.
- For background/reference links, see `../../docs/nifi-links.md`.
