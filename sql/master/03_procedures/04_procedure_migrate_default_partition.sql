CREATE OR REPLACE PROCEDURE migrate_from_default_partition()
LANGUAGE plpgsql
AS $$
DECLARE
    partition_date DATE;
    moved_count INTEGER := 0;
    total_moved INTEGER := 0;
BEGIN
    FOR partition_date IN
        SELECT DISTINCT DATE_TRUNC('month', date)::DATE
        FROM t1_default
    LOOP
        PERFORM ensure_partition_exists(partition_date);

        WITH moved_rows AS (
            DELETE FROM t1_default
            WHERE DATE_TRUNC('month', date) = partition_date
            RETURNING *
        )
        INSERT INTO t1
        SELECT * FROM moved_rows;

        GET DIAGNOSTICS moved_count = ROW_COUNT;
        total_moved := total_moved + moved_count;

        RAISE NOTICE 'Migrated % rows from default partition to partition for %',
            moved_count, TO_CHAR(partition_date, 'YYYY-MM');
    END LOOP;

    IF total_moved > 0 THEN
        RAISE NOTICE 'Total migrated: % rows from default partition', total_moved;
    ELSE
        RAISE NOTICE 'No rows to migrate from default partition';
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        RAISE WARNING 'migrate_from_default_partition error: %', SQLERRM;
        RAISE;
END;
$$;
