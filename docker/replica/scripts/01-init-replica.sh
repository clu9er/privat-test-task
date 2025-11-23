#!/bin/bash
set -e

echo "=== Waiting for master to be ready ==="

until PGPASSWORD=postgres psql -h pg-master -U postgres -d demo -c '\q' 2>/dev/null; do
  echo "Master is unavailable - waiting..."
  sleep 3
done

echo "✓ Master is ready!"

SQL_COMMON="/sql/common"
SQL_REPLICA="/sql/replica"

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
echo "Step 2.1: Creating ensure partition exists function..."
execute_sql "$SQL_COMMON/02_functions/01_function_ensure_partition.sql"

echo "=== Phase 3: Procedures ==="
echo "Step 3.1: Creating migrate default partition procedure..."
execute_sql "$SQL_COMMON/03_procedures/01_procedure_migrate_default_partition.sql"

echo "=== Phase 4: Replication ==="
echo "Step 4.1: Setting up subscription..."
execute_sql "$SQL_REPLICA/02_replication/01_setup_subscription.sql"

echo "=== Phase 5: Initial Setup ==="
echo "Step 5.1: Creating partition for current month..."
execute_sql "$SQL_COMMON/04_initial/01_create_current_partition.sql"

echo "=== Phase 6: Jobs ==="
echo "Step 6.1: Setting up cron jobs..."
execute_sql "$SQL_REPLICA/05_jobs/01_setup_cron_jobs.sql"

echo "=== Replica initialization completed successfully! ==="
