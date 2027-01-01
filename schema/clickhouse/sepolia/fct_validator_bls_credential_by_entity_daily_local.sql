CREATE TABLE sepolia.fct_validator_bls_credential_by_entity_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC) of the snapshot' CODEC(DoubleDelta, ZSTD(1)),
    `epoch` UInt32 COMMENT 'Epoch of the latest validator snapshot of the day' CODEC(DoubleDelta, ZSTD(1)),
    `epoch_start_date_time` DateTime COMMENT 'Wall clock time when the snapshot epoch started' CODEC(DoubleDelta, ZSTD(1)),
    `organisation` String COMMENT 'Organisation whose staking product holds the stake, from the current row of dim_validator_attribution, unknown when the validator has none' CODEC(ZSTD(1)),
    `operator_organisation` String COMMENT 'Organisation that runs the validator keys, as organisation' CODEC(ZSTD(1)),
    `state` LowCardinality(String) COMMENT 'pending: not active yet. active: active, and attested since the Monday 26 weeks before the week of the snapshot, or activated since then. silent: active since before then, without an attestation. exited: exited, so its balance stays until the credentials change',
    `validator_count` UInt32 COMMENT 'Validators with 0x00 withdrawal credentials' CODEC(ZSTD(1)),
    `balance` UInt64 COMMENT 'Their balance in Gwei' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_validator_bls_credential_by_entity_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY (day_start_date, organisation, operator_organisation, state)
SETTINGS index_granularity = 8192
COMMENT 'Validators that still have 0x00 (BLS) withdrawal credentials and their balance, by organisation, operator organisation and whether they still attest. Rebuilt hourly from the current validator state, so a day holds the state of its last hourly run, there is no history before the table was created, and a missed day is not filled in later. A group that empties later in the day keeps a row of zeros. Attribution includes Stakalytics data (pintail.xyz/staking, CC BY 4.0)'
