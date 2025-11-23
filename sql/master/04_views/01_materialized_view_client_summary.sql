CREATE MATERIALIZED VIEW client_amount_summary_view AS
SELECT
    (message->>'client_id')::INTEGER as client_id,
    message ->> 'operation_type' as operation_type,
    SUM(amount) as total_amount,
    COUNT(*) as operation_count
FROM t1
WHERE state = 1
GROUP BY message ->> 'client_id', message ->> 'operation_type';

CREATE UNIQUE INDEX idx_client_summary_unique
ON client_amount_summary_view (client_id, operation_type);
