#!/bin/bash
set -e

echo "=== Starting database initialization ==="

SQL_COMMON="/sql/common"
SQL_MASTER="/sql/master"

execute_sql() {
    local file=$1
    echo "Executing: ${file}"

    if psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" -f "$file"; then
        echo "✓ Success: ${file}"
    else
        echo "✗ Failed: ${file}"
        exit 1
    fi
}

echo "=== Phase 1: Schema ==="
echo "Step 1.1: Creating table t1..."
execute_sql "$SQL_COMMON/01_schema/01_create_table_t1.sql"

echo "Step 1.2: Creating indexes..."
execute_sql "$SQL_COMMON/01_schema/02_create_indexes.sql"

echo "=== Phase 2: Functions ==="
echo "Step 2.1: Creating materialized view refresh function..."
execute_sql "$SQL_MASTER/02_functions/02_function_refresh_materialized_view.sql"

echo "Step 2.2: Creating ensure partition exists function..."
execute_sql "$SQL_MASTER/02_functions/04_function_ensure_partition.sql"

echo "=== Phase 3: Procedures ==="
echo "Step 3.1: Creating generate data procedure..."
execute_sql "$SQL_MASTER/03_procedures/01_procedure_generate_data.sql"

echo "Step 3.2: Creating insert data procedure..."
execute_sql "$SQL_MASTER/03_procedures/02_procedure_insert_data.sql"

echo "Step 3.3: Creating update data procedure..."
execute_sql "$SQL_MASTER/03_procedures/03_procedure_update_data.sql"

echo "Step 3.4: Creating migrate default partition procedure..."
execute_sql "$SQL_MASTER/03_procedures/04_procedure_migrate_default_partition.sql"

echo "=== Phase 4: Views ==="
echo "Step 4.1: Creating materialized view for client summary..."
execute_sql "$SQL_MASTER/04_views/01_materialized_view_client_summary.sql"

echo "=== Phase 5: Replication Setup ==="
echo "Step 5.1: Setting up publication for replication..."
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
     -v replicator_password="${REPLICATOR_PASSWORD:-replicator_password}" \
     -f "$SQL_MASTER/07_replication/01_setup_publication.sql"

echo "=== Phase 6: Data ==="
echo "Step 6.1: Seeding initial data (120k records)..."
execute_sql "$SQL_MASTER/05_data/01_seed_initial_data.sql"

echo "Step 6.2: Creating partition for current month..."
execute_sql "$SQL_COMMON/04_initial/01_create_current_partition.sql"

echo "=== Phase 7: Jobs ==="
echo "Step 7.1: Setting up cron jobs..."
execute_sql "$SQL_MASTER/06_jobs/01_setup_cron_jobs.sql"

echo "=== Database initialization completed successfully! ==="
