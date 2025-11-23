CREATE OR REPLACE PROCEDURE update_data()
LANGUAGE plpgsql
AS $$
DECLARE
    ts TIMESTAMP := NOW();
    current_seconds SMALLINT := EXTRACT(SECOND FROM ts)::SMALLINT;
BEGIN

    IF current_seconds % 2 = 0 THEN
        UPDATE t1
        SET state = 1
        WHERE id % 2 = 0 AND state = 0;
    ELSE
        UPDATE t1
        SET state = 1
        WHERE id % 2 = 1 AND state = 0;
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        RAISE WARNING 'update_data error: %', SQLERRM;
        RAISE;
END;
$$;
