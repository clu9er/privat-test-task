CREATE OR REPLACE PROCEDURE migrate_from_default_partition()
LANGUAGE plpgsql
AS $$
DECLARE
    partition_date DATE;
    partition_name TEXT;
    start_date DATE;
    end_date DATE;
    moved_count INTEGER := 0;
    total_moved INTEGER := 0;
    partition_exists BOOLEAN;
BEGIN
    FOR partition_date IN
        SELECT DISTINCT DATE_TRUNC('month', date)::DATE
        FROM t1_default
    LOOP
        partition_name := 't1_' || TO_CHAR(partition_date, 'YYYY_MM');
        start_date := DATE_TRUNC('month', partition_date);
        end_date := start_date + INTERVAL '1 month';

        SELECT EXISTS (
            SELECT 1
            FROM pg_class c
            JOIN pg_namespace n ON n.oid = c.relnamespace
            WHERE c.relname = partition_name
            AND n.nspname = 'public'
        ) INTO partition_exists;

        IF NOT partition_exists THEN
            EXECUTE format('CREATE TEMP TABLE temp_partition AS
                           SELECT * FROM t1_default
                           WHERE DATE_TRUNC(''month'', date) = %L', partition_date);

            GET DIAGNOSTICS moved_count = ROW_COUNT;

            EXECUTE format('DELETE FROM t1_default
                           WHERE DATE_TRUNC(''month'', date) = %L', partition_date);

            EXECUTE format(
                'CREATE TABLE IF NOT EXISTS %I PARTITION OF t1
                 FOR VALUES FROM (%L) TO (%L)',
                partition_name,
                start_date,
                end_date
            );

            EXECUTE format('INSERT INTO t1 SELECT * FROM temp_partition');

            DROP TABLE IF EXISTS temp_partition;

            total_moved := total_moved + moved_count;

            RAISE NOTICE 'Created partition % and migrated % rows',
                partition_name, moved_count;
        ELSE
            WITH moved_rows AS (
                DELETE FROM t1_default
                WHERE DATE_TRUNC('month', date) = partition_date
                RETURNING *
            )
            INSERT INTO t1
            SELECT * FROM moved_rows;

            GET DIAGNOSTICS moved_count = ROW_COUNT;
            total_moved := total_moved + moved_count;

            RAISE NOTICE 'Migrated % rows to existing partition %',
                moved_count, partition_name;
        END IF;
    END LOOP;

    IF total_moved > 0 THEN
        RAISE NOTICE 'Total migrated: % rows from default partition', total_moved;
    ELSE
        RAISE NOTICE 'No rows to migrate from default partition';
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        RAISE WARNING 'migrate_from_default_partition error: %', SQLERRM;
        DROP TABLE IF EXISTS temp_partition;
        RAISE;
END;
$$;
