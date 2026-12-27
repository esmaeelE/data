# Apache Airflow (Docker, dev)

Local development Airflow stack based on the official Docker Compose pattern.

## Stack

- **Airflow:** 3.0.0 (CeleryExecutor)
- **Database:** PostgreSQL
- **Broker/Backend:** Redis
- **UI/API:** `http://localhost:8080`

## Quick start

```bash
cp .env.example .env
# On Linux, set AIRFLOW_UID to your host uid (e.g. 1000)
# echo "AIRFLOW_UID=$(id -u)" > .env

./install.sh
```

`install.sh` will create runtime directories, initialize the metadata DB, create the default dev user, and start the stack.

## Manual steps

```bash
mkdir -p dags logs plugins config
echo "AIRFLOW_UID=$(id -u)" > .env
docker compose run --rm airflow-cli airflow config list
docker compose up airflow-init
docker compose up -d
```

## Useful commands

```bash
# Run airflow CLI commands inside the container
./airflow.sh version
./airflow.sh info

# Stop and remove containers + volumes
docker compose down -v
```

## Notes

- **Dev only.** This setup is intended for localhost use.
- Default credentials (created by init): `airflow` / `airflow`.
- Host port is configurable via `AIRFLOW_WEB_PORT` in `.env` (default `8080`); NiFi also defaults to `8080`, so move one of them if you run both.
- `AIRFLOW__CORE__FERNET_KEY` is empty in `docker-compose.yaml` by default; set a real key for any persistent/non-local environment.
- The init service creates and chowns `/opt/airflow/{dags,logs,plugins,config}` to match the mounted volumes.
