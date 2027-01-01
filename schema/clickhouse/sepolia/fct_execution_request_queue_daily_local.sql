CREATE TABLE sepolia.fct_execution_request_queue_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `contract` LowCardinality(String) COMMENT 'withdrawal for the EIP-7002 contract, which takes exits and partial withdrawals, or consolidation for the EIP-7251 one' CODEC(ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `max_excess` UInt64 COMMENT 'The contract\\'s highest excess after a block of the day. It sets the fee in wei for each request in the next block: fake_exponential(1, excess, 17)' CODEC(ZSTD(1)),
    `expensive_seconds` UInt32 COMMENT 'Seconds of the day the fee was over 0.001 ETH' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_execution_request_queue_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY (contract, day_start_date)
SETTINGS index_granularity = 8192
COMMENT 'The highest excess of the withdrawal and consolidation request contracts on each day, and how long it kept their fee over 0.001 ETH'
