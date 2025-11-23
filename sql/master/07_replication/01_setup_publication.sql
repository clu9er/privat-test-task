CREATE USER replicator WITH REPLICATION PASSWORD :'replicator_password';

GRANT CONNECT ON DATABASE demo TO replicator;
GRANT USAGE ON SCHEMA public TO replicator;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO replicator;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO replicator;
GRANT SELECT ON t1 TO replicator;

CREATE PUBLICATION t1_publication
FOR TABLE t1
WITH (publish_via_partition_root = true);
