CREATE TABLE holesky.fct_address_call_by_caller_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The UTC day' CODEC(DoubleDelta, ZSTD(1)),
    `address` String COMMENT 'The address called, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `caller_address` String COMMENT 'The execution context that made the call (the transaction sender for a direct call), lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `call_type` LowCardinality(String) COMMENT 'CALL, STATICCALL, DELEGATECALL or CALLCODE. A transaction calling the address directly counts as CALL' CODEC(ZSTD(1)),
    `transaction_count` UInt32 COMMENT 'Number of transactions in which the caller called the address this way on the day' CODEC(ZSTD(1)),
    `call_count` UInt32 COMMENT 'Number of such calls on the day' CODEC(ZSTD(1)),
    `last_block_number` UInt64 COMMENT 'The last block of the day with such a call' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_address_call_by_caller_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(day_start_date)
ORDER BY (address, day_start_date, caller_address, call_type)
SETTINGS index_granularity = 8192
COMMENT 'Calls to every address per UTC day, caller and call type, at any depth, from execution traces. Calls into a precompile appear only when a transaction is sent straight to it or a call carries value'
