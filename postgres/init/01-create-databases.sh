#!/bin/sh
set -eu

create_database() {
    database="$1"
    psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
SELECT 'CREATE DATABASE $database'
WHERE NOT EXISTS (
    SELECT FROM pg_database WHERE datname = '$database'
)\gexec
EOSQL
}

create_database dev_dashboard
create_database knowledge_system
create_database knowledge_base
create_database team_task_manager
