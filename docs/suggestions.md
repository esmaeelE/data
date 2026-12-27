# Suggestions / Next Improvements

Remaining actionable improvements for this repository, prioritized.

## 1) Secrets & supply-chain cleanup (high)

- **Sanitize NiFi baseline**: Done — `services/nifi/conf.tar.gz` was rebuilt with freshly generated dev `keystore.p12`/`truststore.p12` (password `CHANGE_ME`, matching the redacted `nifi.properties`), and stray empty repository directories plus a `.swp` file were dropped. Still open: document a “generate dev certs/config” script.
- **Secret scanning**: Add a secret scanner in CI/pre-commit (e.g., `gitleaks` or `detect-secrets`) to prevent reintroducing credentials.
- **History rewrite**: Done — both commits were rewritten to swap in the sanitized tarball and the redacted `NiFi/nifi.properties`, `airflow/.env` was dropped, and `main` was force-pushed. Caveat: the repo is public, so GitHub may keep unreachable objects until its GC and any earlier clone still holds the old files — treat the old keystores/passwords as exposed and rotate anything reused outside this sandbox.

## 2) Image pinning & reproducibility (high)

- **Pin images**: Replace `:latest` tags with vetted version tags or digests in `services/nifi/compose.yml` and `services/airflow/docker-compose.yaml` (`apache/nifi`, `postgres`, `redis`).
- **Update policy**: Add a short “Update policy” section in docs describing how/when to bump image versions and validate upgrades.
- **Compatibility matrix**: Document tested Docker/Compose versions, host ports, and default dev credentials.

## 3) Runtime hardening & configuration (medium)

- **Airflow secrets**: Make sensitive values configurable via `.env`/secrets. Set a real `AIRFLOW__CORE__FERNET_KEY`, avoid default `airflow/airflow` outside local dev, and document key generation.
- **NiFi readiness**: Add a Docker healthcheck for NiFi and explicit readiness/startup checks in docs/Make targets.
- **Port standardization**: Make Airflow host port configurable (e.g., `AIRFLOW_WEB_PORT`) like NiFi’s `NIFI_WEB_PORT`, and document a default non-conflicting port convention.

## 4) Data persistence & backup (medium)

- **Backup/restore**: Document and script backup/restore for Airflow Postgres volume and NiFi flow/config/state. Consider `scripts/` plus `make backup-*` / `make restore-*` targets.
- **NiFi volumes**: Clarify volume strategy. Only `conf/` is mounted; flowfile/content/provenance/state repositories live at `NIFI_HOME/...` (outside the mount) in image-declared anonymous volumes, so flow data is ephemeral and `make down-nifi` (`down -v`) reclaims it. Add named volumes if persistence is wanted.

## 5) Integration roadmap (medium)

- **Kafka dev setup**: Add `services/kafka/` (or a documented external dependency) and a minimal NiFi → Kafka → consumer example aligned with `docs/architecture.md`.
- **Composable networking**: Define environment/network naming conventions so services can be composed together later (shared Docker network, documented service names, env-driven endpoints).

## 6) CI / DX polish (low)

- **Validation parity**: Add a `make validate` target that mirrors CI checks (yamllint, shellcheck, markdownlint, compose config validation).
- **Automated updates**: Add Renovate/Dependabot for GitHub Actions, Docker images, and pre-commit hook versions.
- **Docs lint coverage**: Ensure markdownlint-cli2/config behavior is consistent locally, in pre-commit, and in CI.
