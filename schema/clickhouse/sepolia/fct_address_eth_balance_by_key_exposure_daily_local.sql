CREATE TABLE sepolia.fct_address_eth_balance_by_key_exposure_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'UTC day the balances are at the end of' CODEC(DoubleDelta, ZSTD(1)),
    `key_exposure` LowCardinality(String) COMMENT 'contract, signed or never_signed, as in fct_address_eth_balance_daily' CODEC(ZSTD(1)),
    `eth_tier` UInt32 COMMENT 'Lower bound of the balance band in ETH: 1, 10, 100, 1000, 10000 or 100000. Each band runs up to the next' CODEC(ZSTD(1)),
    `usd_tier` UInt64 COMMENT 'Lower bound of the balance band in US dollars at the day\\'s closing ETH/USD price: 1000000, 10000000, 100000000 or 1000000000, each running up to the next, or 0 below 1000000 or without a price' CODEC(ZSTD(1)),
    `address_count` UInt32 COMMENT 'Addresses in the band' CODEC(ZSTD(1)),
    `balance` UInt256 COMMENT 'Their combined balance in wei' CODEC(ZSTD(1)),
    `eth_usd_price` Nullable(Float64) COMMENT 'Closing Chainlink ETH/USD price of the day used for usd_tier, null without one' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_address_eth_balance_by_key_exposure_daily_local', '{replica}', updated_date_time)
PARTITION BY toYYYYMM(day_start_date)
ORDER BY (day_start_date, key_exposure, eth_tier, usd_tier)
SETTINGS index_granularity = 8192
COMMENT 'Addresses holding at least 1 ETH and their combined balance per UTC day, key exposure and balance band'
