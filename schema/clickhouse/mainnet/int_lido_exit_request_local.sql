CREATE TABLE mainnet.int_lido_exit_request_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `staking_module_id` UInt32 COMMENT 'Lido staking router module ID of the validator' CODEC(ZSTD(1)),
    `node_operator_id` UInt64 COMMENT 'Node operator ID within the module' CODEC(ZSTD(1)),
    `validator_index` UInt32 COMMENT 'Beacon chain index of the validator Lido asked to exit' CODEC(ZSTD(1)),
    `pubkey` String COMMENT 'Validator public key, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `event_block_number` UInt64 COMMENT 'Execution block number the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `event_date_time` DateTime COMMENT 'Wall clock time of the block the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Execution transaction hash that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Log index of the event within the block' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_lido_exit_request_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(event_date_time)
ORDER BY (validator_index, event_block_number, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Validator exits Lido requested through its validators exit bus oracle, one row per ValidatorExitRequest event. A validator can be requested more than once'
