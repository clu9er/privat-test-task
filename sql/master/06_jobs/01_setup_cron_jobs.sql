CREATE EXTENSION IF NOT EXISTS pg_cron;

SELECT cron.schedule(
    'insert_data_job',
    '5 seconds',
    'CALL insert_data();'
);

SELECT cron.schedule(
    'update_data_job',
    '3 seconds',
    'CALL update_data();'
);

SELECT cron.schedule(
    'migrate_default_partition_job',
    '*/5 * * * *',
    'CALL migrate_from_default_partition();'
);

SELECT cron.schedule(
    'refresh_materialized_view_job',
    '* * * * *',
    'REFRESH MATERIALIZED VIEW CONCURRENTLY client_amount_summary_view;'
);
