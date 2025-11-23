DO $$
DECLARE
    date_from DATE := '2025-01-01';
    date_to   DATE := '2025-04-30';
BEGIN
    CALL generate_data(date_from, date_to);
END;
$$;
