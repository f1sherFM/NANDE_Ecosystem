# Dev Dashboard Service Center

Dev Dashboard is the local control center for the NANDE ecosystem.

The Home page shows a service panel with:

- quick links to all four services
- the role of each service
- live health status
- readiness status where a readiness endpoint exists
- product summary metrics from each service
- recent items from each service

## Public URLs vs Internal URLs

The app switcher uses public browser URLs:

- `DEV_DASHBOARD_URL`
- `KNOWLEDGE_SYSTEM_URL`
- `KNOWLEDGE_BASE_URL`
- `TASK_MANAGER_URL`

The service status panel uses health/readiness URLs:

- `DEV_DASHBOARD_HEALTH_URL`
- `KNOWLEDGE_SYSTEM_HEALTH_URL`
- `KNOWLEDGE_BASE_HEALTH_URL`
- `TASK_MANAGER_HEALTH_URL`
- `TASK_MANAGER_READINESS_URL`
- `DEV_DASHBOARD_SUMMARY_URL`
- `KNOWLEDGE_SYSTEM_SUMMARY_URL`
- `KNOWLEDGE_BASE_SUMMARY_URL`
- `TASK_MANAGER_SUMMARY_URL`

In plain local development these can point to `127.0.0.1` ports. In Docker Compose, Dev Dashboard runs inside a container, so the compose layer overrides them with service-to-service URLs such as `http://knowledge-system:8000/healthz/`.

Compose uses hyphenated network aliases for these checks because Django rejects underscores in HTTP hostnames.

## Timeout

`ECOSYSTEM_HEALTH_TIMEOUT` controls per-endpoint timeout in seconds. The default is `0.8`.

The Home page should stay responsive even if one service is offline.
