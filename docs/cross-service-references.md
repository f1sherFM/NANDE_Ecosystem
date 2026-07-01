# Cross-Service Reference Model

This document defines how NANDE services should refer to objects owned by other services.

The first implementation should use deep links. Direct database joins across services are not allowed.

## Reference Shape

A cross-service reference should contain:

```json
{
  "service": "knowledge_system",
  "object_type": "note",
  "object_ref": "django-orm",
  "title": "Django ORM",
  "url": "http://127.0.0.1:8102/notes/django-orm/",
  "relationship": "related"
}
```

Fields:

- `service`: canonical service id from `service-catalog.yml`
- `object_type`: stable object type inside that service
- `object_ref`: slug, uuid, integer id, or another stable lookup value
- `title`: display label cached by the source service
- `url`: browser-facing deep link
- `relationship`: why this object is linked

## Canonical Service IDs

- `dev_dashboard`
- `knowledge_system`
- `knowledge_base`
- `team_task_manager`

## Canonical Object Types

### Dev Dashboard

- `goal`
- `habit`
- `daily_review`
- `weekly_reflection`
- `project_snapshot`

### Knowledge System

- `note`
- `hub_note`
- `tag`

### Knowledge Base

- `reference_note`
- `tag`
- `comment`

### Team Task Manager

- `workspace`
- `project`
- `task`
- `comment`
- `activity_log`

## Relationship Vocabulary

Use a small vocabulary first:

- `related`
- `source`
- `supports`
- `blocks`
- `implements`
- `documents`
- `inspired_by`

Do not create a complex graph model until the actual workflows prove it is needed.

## Integration Rules

1. Store references as plain structured data in the source service.
2. Store the URL as a cached deep link so the UI works even before APIs exist.
3. Do not require the target service to be online to render a source page.
4. Validate target existence only when a workflow explicitly needs validation.
5. Prefer slugs for human-facing objects and UUIDs for invitation/security objects.
6. Cross-service writes should not exist in the first integration pass.

## First Useful Link Scenarios

### Dev Dashboard -> Knowledge System

A goal or project snapshot can link to a hub note.

Example:

```json
{
  "service": "knowledge_system",
  "object_type": "hub_note",
  "object_ref": "nande-ecosystem",
  "title": "NANDE Ecosystem",
  "url": "http://127.0.0.1:8102/notes/nande-ecosystem/",
  "relationship": "supports"
}
```

### Team Task Manager -> Knowledge Base

A task can link to a reference note that documents implementation details.

Example:

```json
{
  "service": "knowledge_base",
  "object_type": "reference_note",
  "object_ref": "docker-compose-deployment",
  "title": "Docker Compose Deployment",
  "url": "http://127.0.0.1:8103/notes/docker-compose-deployment/",
  "relationship": "documents"
}
```

### Knowledge System -> Team Task Manager

A PKM note can link to a task or project that turns an idea into execution.

Example:

```json
{
  "service": "team_task_manager",
  "object_type": "task",
  "object_ref": "build-app-switcher",
  "title": "Build app switcher",
  "url": "http://127.0.0.1:8104/workspaces/nande/projects/ecosystem/tasks/build-app-switcher/",
  "relationship": "implements"
}
```

## Later API Contract

When APIs are added, start with read-only endpoints:

- `GET /api/ecosystem/search/?q=...`
- `GET /api/ecosystem/recent/`
- `GET /api/ecosystem/object/<object_type>/<object_ref>/`

The response should not expose internal model details. It should return cards or compact object summaries:

```json
{
  "service": "knowledge_system",
  "object_type": "note",
  "object_ref": "django-orm",
  "title": "Django ORM",
  "summary": "Notes about Django ORM patterns.",
  "url": "http://127.0.0.1:8102/notes/django-orm/",
  "updated_at": "2026-06-29T10:00:00Z"
}
```
