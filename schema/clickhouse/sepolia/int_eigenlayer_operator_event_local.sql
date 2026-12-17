CREATE TABLE sepolia.int_eigenlayer_operator_event_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `event_name` LowCardinality(String) COMMENT 'operator_registered, operator_details_modified, delegation_approver_updated, operator_metadata_uri_updated, operator_avs_registered, operator_avs_deregistered, avs_metadata_uri_updated, operator_set_created, operator_added_to_operator_set or operator_removed_from_operator_set',
    `contract_name` LowCardinality(String) COMMENT 'The contract that emitted the event: delegation_manager, avs_directory or allocation_manager',
    `operator` String COMMENT 'The operator, lowercase 0x-prefixed, empty for AVS and operator set events' CODEC(ZSTD(1)),
    `avs` String COMMENT 'The AVS for AVS registration, AVS metadata and operator set events, lowercase 0x-prefixed, otherwise empty' CODEC(ZSTD(1)),
    `operator_set_id` Nullable(UInt32) COMMENT 'The operator set id within the AVS, for operator set events' CODEC(ZSTD(1)),
    `delegation_approver` String COMMENT 'The delegation approver of the operator, for registration and approver events, lowercase 0x-prefixed, otherwise empty' CODEC(ZSTD(1)),
    `metadata_uri` String COMMENT 'The metadata URI for metadata events, otherwise empty' CODEC(ZSTD(1)),
    `event_block_number` UInt64 COMMENT 'Execution block number the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `event_date_time` DateTime COMMENT 'Timestamp of the block the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Execution transaction hash that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Log index of the event within the block' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_eigenlayer_operator_event_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(event_date_time)
ORDER BY (operator, event_block_number, log_index)
SETTINGS index_granularity = 8192
COMMENT 'EigenLayer operator registration, metadata, AVS registration and operator set membership events'
