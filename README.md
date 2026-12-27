# Data Platform (Dev Stack)

> Lightweight Docker-based sandbox for experimenting with data engineering tools locally.

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](./LICENSE)
[![Status: Dev](https://img.shields.io/badge/status-dev-orange.svg)](#roadmap)
[![Docker Compose](https://img.shields.io/badge/docker-compose-2496ED?logo=docker&logoColor=white)](https://docs.docker.com/compose/)

A small, evolving local stack for exploring **Apache NiFi** and **Apache Airflow** workflows.  
This repository is intentionally simple and **not production-ready**.

---

## Contents

- [Repository Structure](#repository-structure)
- [Services](#services)
  - [Apache Airflow](#apache-airflow-servicesairflow)
  - [Apache NiFi](#apache-nifi-servicesnifi)
  - [Kafka (Planned)](#kafka-planned)
- [Development](#development)
- [Security Notes](#security-notes)
- [Roadmap](#roadmap)
- [License](#license)

---

## Repository Structure

```text
.
├── .github/workflows/        # CI lint/validation
├── docs/                     # Docs, references, and plans
│   ├── architecture.md       # Planned component/data-flow overview
│   ├── kafka.md              # Kafka references
│   ├── nifi-links.md         # NiFi reference links
│   └── suggestions.md        # Prioritized next improvements
├── services/
│   ├── airflow/              # Apache Airflow (CeleryExecutor)
│   │   ├── .env.example
│   │   ├── README.md
│   │   ├── docker-compose.yaml
│   │   ├── install.sh
│   │   └── ...
│   └── nifi/                 # Apache NiFi (HTTP, dev)
│       ├── .env.example
│       ├── README.md
│       ├── compose.yml
│       ├── conf.tar.gz
│       └── reference/
│           └── nifi.properties
├── .editorconfig
├── .gitignore
├── .markdownlint-cli2.jsonc  # markdownlint-cli2 (extends .markdownlint.json)
├── .markdownlint.json        # markdownlint rules
├── .pre-commit-config.yaml
├── .yamllint.yml
├── LICENSE
├── Makefile
└── README.md
```

---

## Services

| Service | Path | Default UI | Notes |
| --- | --- | --- | --- |
| **Apache Airflow** | `services/airflow` | [localhost:8080](http://localhost:8080) | Airflow 3.0.0, CeleryExecutor, Postgres, Redis |
| **Apache NiFi** | `services/nifi` | [localhost:8080](http://localhost:8080) | Dev-only HTTP setup, configurable via `NIFI_WEB_PORT` |
| **Apache Kafka** | `docs/kafka.md` | — | Planned / external reference only |

> [!IMPORTANT]
> **Port conflict:** Airflow and NiFi both default to host port `8080`. Run one at a time, or set `NIFI_WEB_PORT=8081` in `services/nifi/.env`.

### Apache Airflow (`services/airflow`)

Local Airflow stack based on the official Docker Compose pattern.

- **Stack:** Airflow 3.0.0 + PostgreSQL + Redis (CeleryExecutor)
- **Default UI/API:** `http://localhost:8080`
- **Default dev credentials:** `airflow` / `airflow` (created during init)

<details>
<summary><strong>Quick start</strong></summary>

```bash
cd services/airflow
cp .env.example .env        # Linux: set AIRFLOW_UID=$(id -u)
./install.sh
```

</details>

<details>
<summary><strong>Manual setup</strong></summary>

```bash
cd services/airflow
mkdir -p dags logs plugins config
echo "AIRFLOW_UID=$(id -u)" > .env
docker compose run --rm airflow-cli airflow config list
docker compose up airflow-init
docker compose up -d
```

</details>

<details>
<summary><strong>Useful commands</strong></summary>

```bash
./airflow.sh version
./airflow.sh info
docker compose down -v
```

</details>

> [!NOTE]
> Intended for local/dev use only. `AIRFLOW__CORE__FERNET_KEY` is empty by default in the provided compose file; set a real key before any persistent/non-local use.

### Apache NiFi (`services/nifi`)

Local NiFi setup using Docker Compose (HTTP, dev mode).

- **Image:** `apache/nifi:latest`
- **Default UI:** `http://localhost:8080` (configurable)
- **Config:** extracted from `conf.tar.gz` into `./conf`

<details>
<summary><strong>Quick start</strong></summary>

```bash
cd services/nifi
cp .env.example .env        # optional: set NIFI_WEB_PORT
tar xvf conf.tar.gz
docker compose up -d
```

</details>

> [!NOTE]
>
> - `reference/nifi.properties` is a **redacted reference copy** only; runtime config comes from the extracted `conf/`.
> - The extracted `conf/` directory is ignored by `.gitignore`.
> - For reference links, see [`docs/nifi-links.md`](./docs/nifi-links.md).

### Kafka (Planned)

Kafka is not yet included as a local service in this repository.

- References: [`docs/kafka.md`](./docs/kafka.md)
- Planned integration/data flow: [`docs/architecture.md`](./docs/architecture.md)
- Next improvements: [`docs/suggestions.md`](./docs/suggestions.md)

---

## Development

Common commands from the repo root:

```bash
make help
make up-airflow
make up-nifi
make down-all
make lint
```

Quality tooling:

| Tool | Purpose |
| --- | --- |
| `.editorconfig` | Consistent editor defaults |
| `.pre-commit-config.yaml` | Local pre-commit hooks |
| `.yamllint.yml` | YAML lint rules |
| `.markdownlint.json` / `.markdownlint-cli2.jsonc` | Markdown lint rules |
| `.github/workflows/lint.yml` | CI validation (yamllint, ShellCheck, markdownlint, compose config) |

---

## Security Notes

> [!WARNING]
> This repository contains development-oriented configuration and may include dev credentials/keystores in committed archives or history. **Do not reuse them outside local testing.**

- Prefer generating your own NiFi keystores/truststores and Airflow secrets before any non-local deployment.
- Keep `.env` files local; commit only `.env.example` templates.
- See [`docs/suggestions.md`](./docs/suggestions.md) for prioritized security/reproducibility follow-ups.

---

## Roadmap

- [ ] Stand up reproducible, documented runs for NiFi, Hadoop, Metabase, and visualization tooling
- [ ] Add TLS/SSL and proper authentication (LDAP/OIDC as appropriate)
- [ ] Add backup/restore procedures
- [ ] Add Kafka service and end-to-end integration example
- [ ] Pin image versions/digests and add update policy

---

## License

See [`LICENSE`](./LICENSE) (GPL-3.0).
