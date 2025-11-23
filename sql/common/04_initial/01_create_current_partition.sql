DO $$
BEGIN
    PERFORM ensure_partition_exists(CURRENT_DATE);
    RAISE NOTICE 'Ensured partition exists for current month: %', TO_CHAR(CURRENT_DATE, 'YYYY-MM');
END;
$$;
