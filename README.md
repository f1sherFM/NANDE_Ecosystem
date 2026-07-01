# NANDE Ecosystem

This directory is the first orchestration layer for the four independent NANDE services.

It does not merge the projects into one codebase. Each service keeps its own Django app, Dockerfile, migrations, static handling, and tests. This layer only gives them one shared local runtime.

## Services

| Service | Local URL | Compose service | Database |
| --- | --- | --- | --- |
| Dev Dashboard | http://127.0.0.1:8101 | `dev_dashboard` | `dev_dashboard` |
| Knowledge System | http://127.0.0.1:8102 | `knowledge_system` | `knowledge_system` |
| Knowledge Base | http://127.0.0.1:8103 | `knowledge_base` | `knowledge_base` |
| Team Task Manager | http://127.0.0.1:8104 | `team_task_manager` | `team_task_manager` |

PostgreSQL is shared as one container, but each service gets its own database.

## Architecture Docs

- [Ecosystem model](docs/ecosystem-model.md)
- [Cross-service references](docs/cross-service-references.md)
- [Shared language](docs/shared-language.md)
- [Ecosystem URL env config](docs/env-url-config.md)
- [Local orchestration](docs/local-orchestration.md)
- [Ecosystem app switcher](docs/app-switcher.md)
- [Dev Dashboard service center](docs/dev-dashboard-service-center.md)
- [Ecosystem summary endpoints](docs/ecosystem-summary-endpoints.md)
- [Service catalog](service-catalog.yml)

## First Run

Start the ecosystem from this directory:

```powershell
.\nande.cmd
```

The local orchestrator will:

- check that Docker is available and running
- create `.env` from `.env.example` if needed
- run `docker compose up -d --build`
- wait until all service health endpoints respond
- print the local service URLs

## Daily Commands

```powershell
.\nande.cmd              # start everything and wait for health
.\nande.cmd start        # same as default
.\nande.cmd start -NoBuild
.\nande.cmd stop
.\nande.cmd restart
.\nande.cmd status
.\nande.cmd health
.\nande.cmd urls
.\nande.cmd logs
.\nande.cmd logs team_task_manager
```

## Raw Compose Fallback

The orchestrator is intentionally thin. These commands still work when direct Compose control is useful:

```bash
docker compose up --build -d
docker compose ps
docker compose logs -f
docker compose down
docker compose down -v
```

## Health Checks

```bash
curl http://127.0.0.1:8101/healthz/
curl http://127.0.0.1:8102/healthz/
curl http://127.0.0.1:8103/healthz/
curl http://127.0.0.1:8104/healthz/
curl http://127.0.0.1:8104/readyz/
```

## Notes

- The compose stack is local-first and intentionally uses direct ports instead of a reverse proxy.
- The next layer can add Caddy/Nginx and friendly local hostnames.
- Replace all `*_SECRET_KEY` values before any real VPS deployment.
- `SECURE_HSTS_PRELOAD` should stay `False` until a real HTTPS domain is permanently ready for preload.
