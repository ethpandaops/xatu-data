CREATE TABLE sepolia.fct_validator_consolidation_uptake_by_entity_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC) whose end the stake is from' CODEC(DoubleDelta, ZSTD(1)),
    `organisation` String COMMENT 'Organisation whose staking product holds the stake, from the current row of dim_validator_attribution, unknown when not attributed' CODEC(ZSTD(1)),
    `operator_organisation` String COMMENT 'Organisation that runs the validator keys, as organisation' CODEC(ZSTD(1)),
    `consolidatable_effective_balance` UInt64 COMMENT 'Effective balance in Gwei of validators under 512 ETH that had yet to be consolidated: active, not leaving, without 0x00 credentials, and sharing a withdrawal address and attribution with another. Zero for a group whose validators under 512 ETH average 64 ETH or more' CODEC(ZSTD(1)),
    `queued_effective_balance` UInt64 COMMENT 'Effective balance in Gwei of sources under 64 ETH in consolidations that were queued' CODEC(ZSTD(1)),
    `requested_effective_balance_next_28d` UInt64 COMMENT 'Effective balance in Gwei of sources under 64 ETH in consolidations asked for over the 28 days after the day' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_validator_consolidation_uptake_by_entity_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY (day_start_date, organisation, operator_organisation)
SETTINGS index_granularity = 8192
COMMENT 'Stake each organisation and operator organisation could still consolidate at the end of a day, and how much of it was asked to be consolidated over the 28 days after. Written once those 28 days are over. An entity a recount drops keeps a row of zeros. Attribution includes Stakalytics data (pintail.xyz/staking, CC BY 4.0)'
