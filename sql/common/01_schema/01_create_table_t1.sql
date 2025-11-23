CREATE TABLE t1 (
    date DATE NOT NULL,
    id BIGSERIAL,
    amount DECIMAL(19,4) NOT NULL,
    state SMALLINT NOT NULL CHECK (state IN (0, 1)),
    operation_guid UUID NOT NULL,
    message JSONB NOT NULL,

    CHECK (
        message ? 'account_number'
        AND message ? 'client_id'
        AND message ? 'operation_type'
    ),

    CHECK (
        (message->>'client_id') ~ '^\d+$'
    ),

    CHECK (
        (message->>'operation_type') IN ('online', 'offline')
    ),

    CHECK (
        (message->>'account_number') ~ '^UA\d+$'
    ),

    PRIMARY KEY (operation_guid, date)
)
PARTITION BY RANGE (date);

CREATE TABLE t1_default PARTITION OF t1 DEFAULT;
