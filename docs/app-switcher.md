# Ecosystem App Switcher

The app switcher is the first shared user-facing layer across the four independent NANDE services.

It is intentionally small:

- one `NANDE` brand link back to Dev Dashboard
- four app links: `Home`, `Knowledge`, `Base`, `Tasks`
- one active app marked with `aria-current="page"`
- URLs loaded from the shared ecosystem env config

## Contract

Every service exposes these template variables through `core.context_processors.ecosystem`:

- `ecosystem_apps`
- `ecosystem_current_service`
- `ecosystem_urls`

Every service includes:

```django
{% include "includes/ecosystem_switcher.html" %}
```

The switcher must keep working when service URLs change through:

- `DEV_DASHBOARD_URL`
- `KNOWLEDGE_SYSTEM_URL`
- `KNOWLEDGE_BASE_URL`
- `TASK_MANAGER_URL`

## Current Apps

| Label | Service id | Default URL |
| --- | --- | --- |
| Home | `dev_dashboard` | `http://127.0.0.1:8101` |
| Knowledge | `knowledge_system` | `http://127.0.0.1:8102` |
| Base | `knowledge_base` | `http://127.0.0.1:8103` |
| Tasks | `team_task_manager` | `http://127.0.0.1:8104` |

## Verification

The switcher should be checked on desktop and mobile widths:

- present on all four services
- exactly four app links
- exactly one active link
- no page-level horizontal overflow on mobile
- clicking an app link navigates to the target service
