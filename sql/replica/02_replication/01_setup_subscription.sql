CREATE SUBSCRIPTION t1_subscription
    CONNECTION 'service=master_replication'
    PUBLICATION t1_publication
    WITH (
        copy_data = true,
        create_slot = true,
        enabled = true,
        slot_name = 't1_replication_slot',
        synchronous_commit = 'off'
    );
