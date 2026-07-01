# Local Orchestration

Stage 4 makes the ecosystem runnable through one local command.

## Primary Command

Run from `NANDE_Ecosystem`:

```powershell
.\nande.cmd
```

This command starts the full local runtime in the background:

- shared PostgreSQL container
- Dev Dashboard
- Knowledge System
- Knowledge Base
- Team Task Manager

It also creates `.env` from `.env.example` on first run, rebuilds images by default, waits for all HTTP health checks, and prints local URLs.

## Commands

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

## Service Names

Use these names with `logs`:

- `postgres`
- `dev_dashboard`
- `knowledge_system`
- `knowledge_base`
- `team_task_manager`

## What The Command Guarantees

The `start` command is considered successful only when all service health endpoints respond:

- `http://127.0.0.1:8101/healthz/`
- `http://127.0.0.1:8102/healthz/`
- `http://127.0.0.1:8103/healthz/`
- `http://127.0.0.1:8104/healthz/`

If any service does not become healthy within the timeout, the command exits with a non-zero code.

## Raw Compose

The orchestrator wraps Docker Compose and does not replace it. Direct Compose commands remain valid:

```bash
docker compose up --build -d
docker compose ps
docker compose logs -f
docker compose down
docker compose down -v
```
