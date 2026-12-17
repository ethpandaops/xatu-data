CREATE TABLE sepolia.fct_lido_validator_exit_order_by_exit_time_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `exit_slot_start_date_time` DateTime COMMENT 'Wall clock time of the slot that started the exit' CODEC(DoubleDelta, ZSTD(1)),
    `staking_module_id` UInt32 COMMENT 'Lido staking module from the first exit request' CODEC(ZSTD(1)),
    `node_operator_id` UInt64 COMMENT 'Node operator ID within the module, from the first exit request' CODEC(ZSTD(1)),
    `validator_index` UInt32 COMMENT 'The beacon chain validator index' CODEC(ZSTD(1)),
    `status` LowCardinality(String) COMMENT 'exited_after_request, exited_before_request or consolidated_within_lido, as in fct_lido_validator_exit',
    `first_request_date_time` DateTime COMMENT 'Wall clock time of the block of the first exit request' CODEC(ZSTD(1)),
    `exit_type` LowCardinality(String) COMMENT 'How the exit started: voluntary_exit, exit_request (execution layer triggered), consolidation_source or slashed',
    `request_to_exit_seconds` Nullable(Int64) COMMENT 'Seconds from the first exit request to the slot that started the exit. NULL unless exited_after_request' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_lido_validator_exit_order_by_exit_time_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(exit_slot_start_date_time)
ORDER BY (exit_slot_start_date_time, staking_module_id, node_operator_id, validator_index)
SETTINGS index_granularity = 8192
COMMENT 'The Lido validators in fct_lido_validator_exit that Lido requested to exit and whose exit started, keyed by when the exit started, so a time range lists its exits per staking module and node operator'
