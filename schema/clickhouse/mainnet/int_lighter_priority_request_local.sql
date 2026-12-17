CREATE TABLE mainnet.int_lighter_priority_request_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'Chain the request goes to: lighter' CODEC(ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the NewPriorityRequest event' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that queued the request' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the NewPriorityRequest event in the block' CODEC(ZSTD(1)),
    `rollup` String COMMENT 'Lighter rollup contract that queued it, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `sender` String COMMENT 'Account the request is queued for, as emitted: the caller, or the user a messaging contract forwarded' CODEC(ZSTD(1)),
    `serial_id` UInt64 COMMENT 'Position of the request in the priority queue' CODEC(ZSTD(1)),
    `pubdata_type` UInt8 COMMENT 'Request type as emitted, with codes that differ between contract versions' CODEC(ZSTD(1)),
    `pubdata` String COMMENT 'Request data as emitted, 0x-prefixed hex' CODEC(ZSTD(1)),
    `expiration_date_time` DateTime COMMENT 'Time after which an unexecuted request lets anyone put the contract in desert mode' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_lighter_priority_request_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (chain, block_number, transaction_hash, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Every priority request queued on the Lighter rollup contract'
