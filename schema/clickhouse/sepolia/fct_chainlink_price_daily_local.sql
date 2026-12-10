CREATE TABLE sepolia.fct_chainlink_price_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC) of the blocks the answers were published in' CODEC(DoubleDelta, ZSTD(1)),
    `feed` String COMMENT 'Feed name, such as ETH/USD' CODEC(ZSTD(1)),
    `open` Float64 COMMENT 'First answer of the day' CODEC(ZSTD(1)),
    `high` Float64 COMMENT 'Highest answer of the day' CODEC(ZSTD(1)),
    `low` Float64 COMMENT 'Lowest answer of the day' CODEC(ZSTD(1)),
    `close` Float64 COMMENT 'Last answer of the day' CODEC(ZSTD(1)),
    `update_count` UInt32 COMMENT 'Answers published during the day' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_chainlink_price_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY (feed, day_start_date)
SETTINGS index_granularity = 8192
COMMENT 'Daily open, high, low and close of each configured Chainlink price feed'
