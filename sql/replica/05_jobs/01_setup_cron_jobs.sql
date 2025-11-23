CREATE EXTENSION IF NOT EXISTS pg_cron;

SELECT cron.schedule(
    'replica_migrate_default_partition_job',
    '*/5 * * * *',
    'CALL migrate_from_default_partition();'
);
