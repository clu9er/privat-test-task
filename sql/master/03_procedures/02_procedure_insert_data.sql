CREATE OR REPLACE PROCEDURE insert_data()
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO t1 (date, amount, state, operation_guid, message)
    VALUES(
        NOW(),
        round((random() * 10000)::numeric, 2),
        0,
        gen_random_uuid(),
        jsonb_build_object(
            'account_number', 'UA' || (random() * 1e12)::bigint,
            'client_id', (random() * 100000)::bigint,
            'operation_type',
                CASE WHEN random() > 0.5 THEN 'online' ELSE 'offline' END
        )
    );
EXCEPTION
    WHEN OTHERS THEN
        RAISE WARNING 'Error occurred, rollback executed: %', SQLERRM;
        RAISE;
END;
$$;
