# PostgreSQL Test Task

## Description

PostgreSQL database implementation with:
- **Partitioned table T1** (RANGE partitioning by date)
- **Automatic partition management** via scheduled jobs and dynamic functions
- **Materialized views** for client amount aggregation
- **Scheduled jobs** using pg_cron (insert, update, refresh, partition migration)
- **Logical replication** to replica instance

## Architecture

### Table Structure
- **t1**: Main partitioned table with columns:
  - `date` (DATE) - partition key
  - `id` (BIGSERIAL) - auto-incrementing identifier
  - `amount` (DECIMAL) - transaction amount
  - `state` (SMALLINT) - 0 (pending) or 1 (processed)
  - `operation_guid` (UUID) - unique operation identifier
  - `message` (JSONB) - contains account_number, client_id, operation_type

### Key Features
- **120,000+ initial records** spanning 4 months (2025-01-01 to 2025-04-30)
- **Every 5 seconds**: Insert new record with state=0
- **Every 3 seconds**: Update state from 0→1 for even/odd IDs
- **Every minute**: Refresh materialized view with client summaries
- **Every 5 minutes**: Migrate records from default partition to date partitions

## How to Run

```bash
cd docker
docker-compose up -d
```

This starts two PostgreSQL instances:
- **pg-master** on port 5433 (primary instance with all logic)
- **pg-replica** on port 5434 (logical replication subscriber)

All database objects, data, and replication are configured automatically on startup.


## Project Structure

```
.
├── docker/
│   ├── docker-compose.yml          # Container orchestration
│   ├── master/
│   │   ├── config/
│   │   │   ├── postgresql.conf    # Master PostgreSQL config (WAL, replication)
│   │   │   └── pg_hba.conf        # Authentication rules
│   │   └── scripts/
│   │       └── 01-init-master.sh  # Master initialization script
│   └── replica/
│       ├── config/
│       │   ├── postgresql.conf    # Replica PostgreSQL config
│       │   ├── pg_hba.conf        # Authentication rules
│       │   └── .pg_service.conf   # Connection service for replication
│       └── scripts/
│           └── 01-init-replica.sh # Replica initialization script
│
└── sql/
    ├── common/                     # Shared objects for both instances
    │   ├── 01_schema/
    │   │   ├── 01_create_table_t1.sql        # Main partitioned table
    │   │   └── 02_create_indexes.sql         # Indexes on t1
    │   ├── 02_functions/
    │   │   └── 01_function_ensure_partition.sql  # Dynamic partition creation
    │   ├── 03_procedures/
    │   │   └── 01_procedure_migrate_default_partition.sql
    │   └── 04_initial/
    │       └── 01_create_current_partition.sql
    │
    ├── master/                     # Master-specific objects
    │   ├── 02_functions/
    │   │   ├── 02_function_refresh_materialized_view.sql
    │   │   └── 04_function_ensure_partition.sql
    │   ├── 03_procedures/
    │   │   ├── 01_procedure_generate_data.sql      # Seed 120k records
    │   │   ├── 02_procedure_insert_data.sql        # Insert single record
    │   │   ├── 03_procedure_update_data.sql        # Update state 0→1
    │   │   └── 04_procedure_migrate_default_partition.sql
    │   ├── 04_views/
    │   │   └── 01_materialized_view_client_summary.sql
    │   ├── 05_data/
    │   │   └── 01_seed_initial_data.sql           # Generate initial 120k rows
    │   ├── 06_jobs/
    │   │   └── 01_setup_cron_jobs.sql             # 4 scheduled jobs
    │   └── 07_replication/
    │       └── 01_setup_publication.sql           # Logical replication setup
    │
    └── replica/                    # Replica-specific objects
        ├── 02_replication/
        │   └── 01_setup_subscription.sql          # Subscribe to master
        └── 05_jobs/
            └── 01_setup_cron_jobs.sql             # Partition migration only
```

## Reset Database

To completely reset and reinitialize:
```bash
cd docker
docker-compose down -v
docker-compose up -d
```
