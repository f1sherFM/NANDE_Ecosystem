# Ecosystem Summary Endpoints

Each NANDE service exposes a read-only summary endpoint:

```text
/ecosystem/summary/
```

The endpoint is intentionally small and meant for Dev Dashboard cards, not for full data sync.

## Contract

```json
{
  "service": "service_id",
  "status": "ok",
  "generated_at": "2026-07-01T10:00:00+00:00",
  "metrics": [
    { "label": "Open tasks", "value": 12 }
  ],
  "recent_items": [
    { "label": "Recent item", "detail": "Short context", "url": "/relative/url/" }
  ],
  "links": [
    { "label": "Open section", "url": "/relative/url/" }
  ]
}
```

URLs may be relative. Dev Dashboard resolves them against the public service URL before rendering.

## Current Service Metrics

| Service | Examples |
| --- | --- |
| Dev Dashboard | active goals, active habits, today's habit logs, active projects, review state |
| Knowledge System | notes, hub notes, pinned notes, tags, note links |
| Knowledge Base | public notes, total notes, tags, favorites, comments |
| Team Task Manager | workspaces, active projects, open tasks, overdue tasks, high-priority tasks |

## Dev Dashboard Config

Dev Dashboard reads summary URLs from:

- `DEV_DASHBOARD_SUMMARY_URL`
- `KNOWLEDGE_SYSTEM_SUMMARY_URL`
- `KNOWLEDGE_BASE_SUMMARY_URL`
- `TASK_MANAGER_SUMMARY_URL`

In plain local development these can point to `127.0.0.1` ports. In Docker Compose, they are overridden with service-to-service URLs such as `http://knowledge-system:8000/ecosystem/summary/`.
