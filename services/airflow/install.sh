#!/usr/bin/env bash
set -euo pipefail

mkdir -p ./dags ./logs ./plugins ./config
# never truncate a user-edited .env; just make sure AIRFLOW_UID is present
[ -f .env ] || echo "AIRFLOW_UID=$(id -u)" > .env
grep -q '^AIRFLOW_UID=' .env || echo "AIRFLOW_UID=$(id -u)" >> .env

docker compose run airflow-cli airflow config list
docker compose up airflow-init
docker compose up -d
