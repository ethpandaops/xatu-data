CREATE TABLE sepolia.fct_address_key_exposure_settled_transition_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'UTC day the transition happened over, from the end of the day before to the end of this one' CODEC(DoubleDelta, ZSTD(1)),
    `from_key_exposure` LowCardinality(String) COMMENT 'Key exposure at the end of the day before: contract, signed, never_signed, or below_1_eth when the address held less than 1 ETH' CODEC(ZSTD(1)),
    `to_key_exposure` LowCardinality(String) COMMENT 'Key exposure at the end of the day, with the same values' CODEC(ZSTD(1)),
    `eth_tier` UInt32 COMMENT 'Balance band in ETH of the larger of the two balances, as eth_tier in fct_address_eth_balance_by_key_exposure_daily' CODEC(ZSTD(1)),
    `first_signed` Bool COMMENT 'Whether the address signed for the first time over the day, with a transaction or an EIP-7702 authorization, whatever its balance at the end of it' CODEC(ZSTD(1)),
    `address_count` UInt32 COMMENT 'Addresses that made the transition' CODEC(ZSTD(1)),
    `balance_before` UInt256 COMMENT 'Their combined balance in wei at the end of the day before, counting only balances of at least 1 ETH' CODEC(ZSTD(1)),
    `balance_after` UInt256 COMMENT 'Their combined balance in wei at the end of the day, counting only balances of at least 1 ETH' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_address_key_exposure_settled_transition_daily_local', '{replica}', updated_date_time)
PARTITION BY toYYYYMM(day_start_date)
PRIMARY KEY (day_start_date, from_key_exposure, to_key_exposure, eth_tier)
ORDER BY (day_start_date, from_key_exposure, to_key_exposure, eth_tier, first_signed)
SETTINGS index_granularity = 8192
COMMENT 'Addresses that became or stopped being never-signed holders of at least 1 ETH over a UTC day, counting only those that held that state for 7 straight days: the day and the 6 after it when they became one, the 7 days before when they stopped'
