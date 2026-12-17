CREATE TABLE mainnet.dim_eigenlayer_operator_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `operator` String COMMENT 'The operator address, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `registered_block_number` UInt64 COMMENT 'Execution block number the operator first registered in' CODEC(ZSTD(1)),
    `registered_date_time` DateTime COMMENT 'Timestamp of the block the operator first registered in' CODEC(ZSTD(1)),
    `delegation_approver` String COMMENT 'The current delegation approver of the operator, lowercase 0x-prefixed, 0x0000000000000000000000000000000000000000 when anyone may delegate' CODEC(ZSTD(1)),
    `metadata_uri` String COMMENT 'The latest metadata URI of the operator, empty when never set' CODEC(ZSTD(1)),
    `avs_count` UInt32 COMMENT 'AVSs the operator is currently registered with in the AVSDirectory' CODEC(ZSTD(1)),
    `operator_set_count` UInt32 COMMENT 'Operator sets the operator is currently a member of in the AllocationManager' CODEC(ZSTD(1)),
    `delegated_staker_count` UInt32 COMMENT 'Stakers currently delegated to the operator, not counting the operator itself' CODEC(ZSTD(1)),
    `restaked_validator_count` UInt32 COMMENT 'Restaked beacon chain validators whose pod owner is currently delegated to the operator' CODEC(ZSTD(1)),
    `slashing_count` UInt32 COMMENT 'OperatorSlashed events for the operator' CODEC(ZSTD(1)),
    `last_slashed_date_time` Nullable(DateTime) COMMENT 'Timestamp of the block of the latest slashing of the operator, null when never slashed' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/dim_eigenlayer_operator_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(registered_date_time)
ORDER BY operator
SETTINGS index_granularity = 8192
COMMENT 'EigenLayer operators with their registration, current metadata, AVS and operator set registrations, delegated stakers, restaked validators and slashings'
