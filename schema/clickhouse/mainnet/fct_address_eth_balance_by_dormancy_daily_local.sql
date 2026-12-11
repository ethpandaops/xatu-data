CREATE TABLE mainnet.fct_address_eth_balance_by_dormancy_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'UTC day the balances are at the end of' CODEC(DoubleDelta, ZSTD(1)),
    `dormancy` UInt8 COMMENT 'Lower bound of how long the addresses had not signed, in years: 0, 1, 3, 5 or 8. Each band runs up to the next. For address_count and balance it is counted to the end of the day, for woken_address_count and woken_balance to when they signed' CODEC(ZSTD(1)),
    `eth_tier` UInt32 COMMENT 'Lower bound of the balance band in ETH: 1, 10, 100, 1000, 10000 or 100000. Each band runs up to the next' CODEC(ZSTD(1)),
    `usd_tier` UInt64 COMMENT 'Lower bound of the balance band in US dollars at the day\\'s closing ETH/USD price: 1000000, 10000000, 100000000 or 1000000000, each running up to the next, or 0 below 1000000 or without a price' CODEC(ZSTD(1)),
    `address_count` UInt32 COMMENT 'Signed addresses holding at least 1 ETH at the end of the day in the bands' CODEC(ZSTD(1)),
    `balance` UInt256 COMMENT 'Their combined balance in wei' CODEC(ZSTD(1)),
    `woken_address_count` UInt32 COMMENT 'Signed addresses holding at least 1 ETH at the end of the day before that signed on the day after more than a year without signing, as in fct_address_signing_after_dormancy_daily, with their bands from that balance' CODEC(ZSTD(1)),
    `woken_balance` UInt256 COMMENT 'Their combined balance in wei at the end of the day before' CODEC(ZSTD(1)),
    `eth_usd_price` Nullable(Float64) COMMENT 'Closing Chainlink ETH/USD price of the day used for usd_tier, null without one' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_address_eth_balance_by_dormancy_daily_local', '{replica}', updated_date_time)
PARTITION BY toYYYYMM(day_start_date)
ORDER BY (day_start_date, dormancy, eth_tier, usd_tier)
SETTINGS index_granularity = 8192
COMMENT 'Signed addresses holding at least 1 ETH and their combined balance per UTC day, by how long since they last signed and balance band, and those that signed again after more than a year'
