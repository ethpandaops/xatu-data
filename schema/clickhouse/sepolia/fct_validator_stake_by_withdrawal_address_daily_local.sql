CREATE TABLE sepolia.fct_validator_stake_by_withdrawal_address_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC) of the snapshot' CODEC(DoubleDelta, ZSTD(1)),
    `epoch` UInt32 COMMENT 'Epoch of the latest validator snapshot of the day' CODEC(DoubleDelta, ZSTD(1)),
    `epoch_start_date_time` DateTime COMMENT 'Wall clock time when the snapshot epoch started' CODEC(DoubleDelta, ZSTD(1)),
    `withdrawal_address` String COMMENT 'Withdrawal address of 0x01 and 0x02 credentials' CODEC(ZSTD(1)),
    `organisation` LowCardinality(String) COMMENT 'Organisation whose staking product holds the stake, from the current row of dim_validator_attribution, unknown when the validator has none',
    `allocator` LowCardinality(String) COMMENT 'Staking product or protocol module that chose the operator, as organisation',
    `operator_organisation` LowCardinality(String) COMMENT 'Organisation behind the operator, as organisation',
    `operator` String COMMENT 'The single operator running the keys, as organisation' CODEC(ZSTD(1)),
    `principal` LowCardinality(String) COMMENT 'Whose ETH it is, where Stakalytics establishes that it differs from the allocator, as organisation. Current rows of the attribution only',
    `custodian` LowCardinality(String) COMMENT 'Who holds the withdrawal address for another, where Stakalytics establishes it, as organisation. Current rows of the attribution only',
    `validator_count` UInt32 COMMENT 'Active, unslashed validators with this attribution at the address' CODEC(ZSTD(1)),
    `effective_balance` UInt64 COMMENT 'Their effective balance in Gwei' CODEC(ZSTD(1)),
    `compounding_validator_count` UInt32 COMMENT 'Those with 0x02 credentials' CODEC(ZSTD(1)),
    `compounding_effective_balance` UInt64 COMMENT 'Effective balance of those with 0x02 credentials in Gwei' CODEC(ZSTD(1)),
    `large_effective_balances` Array(UInt64) COMMENT 'Effective balance in Gwei of each validator with 512 ETH or more, largest first' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_validator_stake_by_withdrawal_address_daily_local', '{replica}', epoch)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY (day_start_date, withdrawal_address, organisation, allocator, operator_organisation, operator, principal, custodian)
SETTINGS index_granularity = 8192
COMMENT 'Active, unslashed 0x01 and 0x02 stake by withdrawal address and attribution (organisation, allocator, operator organisation, operator, principal and custodian), for each such group holding at least 64 ETH. Rebuilt hourly from the current validator state, so a day holds the state of its last hourly run, there is no history before the table was created, and a missed day is not filled in later. A group that drops below 64 ETH later in the day keeps a row of zeros. Attribution includes Stakalytics data (pintail.xyz/staking, CC BY 4.0)'
