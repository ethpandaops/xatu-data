CREATE TABLE sepolia.fct_address_signing_after_dormancy_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'UTC day the address signed on' CODEC(DoubleDelta, ZSTD(1)),
    `address` String COMMENT 'Address, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block its key signed in that day, the first after more than a year without signing' CODEC(ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of that block' CODEC(ZSTD(1)),
    `previous_block_date_time` DateTime COMMENT 'Timestamp of the block its key last signed in before that' CODEC(ZSTD(1)),
    `dormancy` UInt8 COMMENT 'Lower bound of how long it had not signed, in years: 1, 3, 5 or 8. Each band runs up to the next' CODEC(ZSTD(1)),
    `balance` UInt256 COMMENT 'Balance in wei at the end of the day before' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_address_signing_after_dormancy_daily_local', '{replica}', updated_date_time)
PARTITION BY toYYYYMM(day_start_date)
ORDER BY (day_start_date, address)
SETTINGS index_granularity = 8192
COMMENT 'Addresses holding at least 1 ETH whose key had signed before, signing again after more than a year without signing, per UTC day'
