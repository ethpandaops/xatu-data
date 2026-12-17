CREATE TABLE sepolia.fct_lido_validator_exit_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `validator_index` UInt32 COMMENT 'The beacon chain validator index' CODEC(ZSTD(1)),
    `pubkey` String COMMENT 'Validator public key, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `staking_module_id` Nullable(UInt32) COMMENT 'Lido staking module from the first exit request. NULL without a request' CODEC(ZSTD(1)),
    `node_operator_id` Nullable(UInt64) COMMENT 'Node operator ID within the module, from the first exit request. NULL without a request' CODEC(ZSTD(1)),
    `status` LowCardinality(String) COMMENT 'One of exited_after_request, exited_before_request (the exit started before Lido first requested it), consolidated_within_lido (consolidated into another Lido validator, so the stake stayed in Lido), triggered_by_module (an execution layer exit Lido never requested, such as one a module\\'s ejector triggered), exited_without_request (any other exit or slashing Lido never requested) or requested_not_exited',
    `request_count` UInt32 COMMENT 'Exit requests Lido made for the validator' CODEC(ZSTD(1)),
    `first_request_date_time` Nullable(DateTime) COMMENT 'Wall clock time of the block of the first exit request. NULL without a request' CODEC(ZSTD(1)),
    `first_request_block_number` Nullable(UInt64) COMMENT 'Execution block number of the first exit request. NULL without a request' CODEC(ZSTD(1)),
    `first_request_transaction_hash` Nullable(FixedString(66)) COMMENT 'Transaction hash of the first exit request. NULL without a request' CODEC(ZSTD(1)),
    `exit_type` LowCardinality(Nullable(String)) COMMENT 'How the exit started: voluntary_exit, exit_request (execution layer triggered), consolidation_source or slashed. NULL while not exited' CODEC(ZSTD(1)),
    `exit_slot` Nullable(UInt32) COMMENT 'Slot of the block that started the exit. NULL while not exited' CODEC(ZSTD(1)),
    `exit_slot_start_date_time` Nullable(DateTime) COMMENT 'Wall clock time of the slot that started the exit. NULL while not exited' CODEC(ZSTD(1)),
    `request_to_exit_seconds` Nullable(Int64) COMMENT 'Seconds from the first exit request to the slot that started the exit. NULL unless exited_after_request' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_lido_validator_exit_local', '{replica}', updated_date_time)
PARTITION BY tuple()
ORDER BY validator_index
SETTINGS index_granularity = 8192
COMMENT 'Lido validator exits compared with the exits Lido requested: one row per validator with Lido withdrawal credentials that was requested to exit or started exiting, with the first request, the first operation that started the exit and the time between them'
