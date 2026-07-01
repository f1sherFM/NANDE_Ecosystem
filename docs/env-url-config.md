# Ecosystem URL Environment Config

Stage 3 standardizes the URL configuration used by all NANDE services.

Each service reads the same four environment variables:

```env
DEV_DASHBOARD_URL=http://127.0.0.1:8101
KNOWLEDGE_SYSTEM_URL=http://127.0.0.1:8102
KNOWLEDGE_BASE_URL=http://127.0.0.1:8103
TASK_MANAGER_URL=http://127.0.0.1:8104
```

These values are exposed in Django settings as:

- `DEV_DASHBOARD_URL`
- `KNOWLEDGE_SYSTEM_URL`
- `KNOWLEDGE_BASE_URL`
- `TASK_MANAGER_URL`
- `ECOSYSTEM_URLS`
- `ECOSYSTEM_APPS`
- `ECOSYSTEM_CURRENT_SERVICE`

They are also available to Django templates through `core.context_processors.ecosystem`:

- `ecosystem_urls`
- `ecosystem_apps`
- `ecosystem_current_service`

This prepares the next UI step: a shared app switcher that can be added to each service without hardcoding local ports in templates.

## Current Service Defaults

| Env key | Local default |
| --- | --- |
| `DEV_DASHBOARD_URL` | `http://127.0.0.1:8101` |
| `KNOWLEDGE_SYSTEM_URL` | `http://127.0.0.1:8102` |
| `KNOWLEDGE_BASE_URL` | `http://127.0.0.1:8103` |
| `TASK_MANAGER_URL` | `http://127.0.0.1:8104` |

## Rules

1. Do not hardcode ecosystem service URLs in templates.
2. Do not use old aliases such as `NANDE_HOME_URL`, `NANDE_TASKS_URL`, or `NANDE_LIBRARY_URL`.
3. Compose and VPS deployment should set the four canonical env vars.
4. Future app-switcher UI should read `ecosystem_apps`.
