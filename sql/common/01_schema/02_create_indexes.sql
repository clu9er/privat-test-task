CREATE INDEX idx_t1_state_id ON t1 (state, id) WHERE state = 0;

CREATE INDEX idx_t1_client_operation ON t1
    ((message->>'client_id'), (message->>'operation_type'))
    WHERE state = 1;
