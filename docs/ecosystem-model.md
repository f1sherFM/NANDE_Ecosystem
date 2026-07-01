# NANDE Ecosystem Model

This document defines the shared product and domain model for the NANDE ecosystem.

The ecosystem is intentionally not a merged Django project. It is a set of independent services connected by navigation, links, and later small read APIs.

## North Star

NANDE is a personal operating ecosystem for:

- deciding what matters
- capturing and connecting knowledge
- keeping reusable references
- executing projects and tasks

The system should feel like one personal workspace while keeping service boundaries clean.

## Service Roles

### Dev Dashboard

Canonical service id: `dev_dashboard`

Role: personal operating center.

Primary job:

- show today's personal state
- manage goals, habits, daily reviews, weekly reflection
- keep lightweight personal project snapshots visible
- act as the default landing point for the ecosystem

Owns:

- goals
- habits and habit entries
- daily reviews
- weekly reflections
- personal project snapshots

Does not own:

- durable knowledge notes
- wiki links/backlinks
- public/reference note publishing
- team workspaces
- project task execution

### Knowledge System

Canonical service id: `knowledge_system`

Role: connected thinking and PKM layer.

Primary job:

- capture personal notes
- connect notes through wiki links
- expose backlinks and unlinked mentions
- organize topics through hub notes
- help revisit and navigate a personal knowledge graph

Owns:

- PKM notes
- hub notes
- wiki links
- backlinks
- note tags inside the PKM context

Does not own:

- daily habits or reviews
- operational tasks
- public/private publishing rules for reference articles
- voting/favorites/comment behavior

### Knowledge Base

Canonical service id: `knowledge_base`

Role: structured reference and reusable knowledge library.

Primary job:

- store polished or reusable notes
- support public/private visibility
- expose searchable reference material
- support comments, votes, favorites, and API access

Owns:

- reference notes
- public/private note visibility
- reference tags
- comments
- votes
- favorites

Does not own:

- graph-like PKM relationships
- daily reflections
- habit tracking
- team workspace execution

### Team Task Manager

Canonical service id: `team_task_manager`

Role: execution and collaboration layer.

Primary job:

- manage workspaces
- manage projects and tasks
- support assignments, task status, comments, and activity logs
- provide the strongest operational API surface in the ecosystem

Owns:

- workspaces
- memberships
- invitations
- projects
- tasks
- task comments
- activity logs

Does not own:

- personal goals/habits/reviews
- PKM notes
- reusable reference-library notes

## Boundary Rules

1. Each service owns its own database tables and migrations.
2. No service reads another service's database directly.
3. Cross-service relationships are represented as links or external references, not foreign keys.
4. A service can summarize another service only through a public route, a configured deep link, or a future read API.
5. Duplicated concepts must be named by context:
   - `ProjectSnapshot` in Dev Dashboard is a personal overview object.
   - `Project` in Team Task Manager is an execution object.
   - `Note` in Knowledge System is a PKM object.
   - `Note` in Knowledge Base is a reference/publishing object.
6. The app switcher is shared UX, not shared business logic.
7. Auth can remain separate until there is a concrete need for SSO.

## Ecosystem Layers

### Layer 1: Runtime

Implemented by `NANDE_Ecosystem/docker-compose.yml`.

Responsibilities:

- build all service containers
- run shared PostgreSQL
- create one database per service
- expose local ports
- validate health endpoints

### Layer 2: Product Model

Implemented by this document and `service-catalog.yml`.

Responsibilities:

- define service identity
- define boundaries
- define owned concepts
- define allowed integration patterns

### Layer 3: Shared UX

Planned next.

Responsibilities:

- app switcher
- consistent NANDE naming
- shared service labels
- consistent navigation between services

### Layer 4: Cross-Service Links

Planned after shared UX.

Responsibilities:

- stable object references
- deep links
- optional read APIs
- dashboard summaries from other services

## Current Local URLs

- Dev Dashboard: `http://127.0.0.1:8101`
- Knowledge System: `http://127.0.0.1:8102`
- Knowledge Base: `http://127.0.0.1:8103`
- Team Task Manager: `http://127.0.0.1:8104`

These URLs are local development defaults. Future VPS URLs should be configured through environment variables rather than hardcoded in app logic.
