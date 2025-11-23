CREATE OR REPLACE PROCEDURE generate_data(date_from DATE, date_to DATE)
LANGUAGE plpgsql
AS $$
DECLARE
    partition_date DATE;
BEGIN
    IF date_from IS NULL OR date_to IS NULL THEN
        RAISE EXCEPTION 'date_from and date_to cannot be NULL';
    END IF;

    FOR partition_date IN
        SELECT DISTINCT DATE_TRUNC('month', d)::DATE
        FROM generate_series(date_from, date_to, '1 day'::interval) AS d
    LOOP
        PERFORM ensure_partition_exists(partition_date);
    END LOOP;

    INSERT INTO t1 (date, amount, state, operation_guid, message)
    SELECT
        d::date AS date,
        round((random() * 10000)::numeric, 2) AS amount,
        1 AS state,
        gen_random_uuid() AS operation_guid,
        jsonb_build_object(
            'account_number', 'UA' || (random()*1e12)::bigint,
            'client_id', (random() * 100000)::bigint,
            'operation_type',
                CASE WHEN random() > 0.5 THEN 'online' ELSE 'offline' END
        ) AS message
    FROM generate_series(date_from, date_to, '1 day'::interval) AS d,
         generate_series(1, 1000);

EXCEPTION
    WHEN OTHERS THEN
        RAISE WARNING 'generate_data error: %', SQLERRM;
        RAISE;
END;
$$;
