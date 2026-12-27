# Architecture (Planned)

This repository is a **local development sandbox** for composing a small data platform. The integration below describes the intended direction; only NiFi and Airflow have local Docker setups today.

## Components

| Component | Role | Local setup | Status |
| --- | --- | ---: | --- |
| **Apache NiFi** | Flow-based ingestion, routing, transformation | `services/nifi` | Dev compose available |
| **Apache Kafka** | Event streaming / durable buffer | `docs/kafka.md` (external reference) | Planned |
| **Apache Airflow** | Workflow orchestration / scheduling | `services/airflow` | Dev compose available |

## Intended data flow (target)

```text
[Sources / Files / APIs]
          |
          v
      Apache NiFi  -- ingest, validate, route, transform
          |
          v
      Apache Kafka -- buffer / stream / decouple producers & consumers
          |
          v
   Consumers / Sinks  (DB, object storage, analytics, etc.)
          ^
          |
      Apache Airflow -- schedule batch jobs, trigger pipelines, monitor workflows
```

## Integration notes

- **NiFi → Kafka**: Use NiFi processors (e.g., PublishKafka/ConsumeKafka) for streaming handoff. Keep schemas/contracts explicit.
- **Airflow ↔ NiFi/Kafka**: Airflow should orchestrate and monitor; avoid duplicating stream-processing logic that belongs in NiFi/Kafka.
- **Local dev ports**: Airflow and NiFi both default to host `8080`. Set `NIFI_WEB_PORT` in `services/nifi/.env` when running both.

## Next documentation steps

- Add a Kafka service compose/setup when the target topology is chosen.
- Document environment variables, credentials/secrets, and network boundaries per service.
- Add backup/restore and observability notes before any non-local deployment.
