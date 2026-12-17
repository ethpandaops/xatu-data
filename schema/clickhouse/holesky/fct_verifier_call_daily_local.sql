CREATE TABLE holesky.fct_verifier_call_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `verifier_address` String COMMENT 'Verifier called, as in int_verifier_precompile_call, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `chain` String COMMENT 'Chain of the first dim_bridge_contract contract on the call path, the verifier first and then its callers nearest first, or empty when none is listed' CODEC(ZSTD(1)),
    `label` String COMMENT 'Label of that contract in dim_bridge_contract, or empty. A verifier reached through two listed contracts of one chain gets a row for each' CODEC(ZSTD(1)),
    `call_count` UInt64 COMMENT 'Calls into the verifier on the day' CODEC(ZSTD(1)),
    `gas` UInt64 COMMENT 'Gas those calls used, everything they called included' CODEC(ZSTD(1)),
    `precompile_addresses` Array(String) COMMENT 'Precompiles the verifier called on the day, sorted' CODEC(ZSTD(1)),
    `precompile_call_counts` Array(UInt64) COMMENT 'Calls to each precompile in precompile_addresses' CODEC(ZSTD(1)),
    `precompile_gas` Array(UInt64) COMMENT 'Gas used by each precompile in precompile_addresses' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_verifier_call_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY (day_start_date, verifier_address, chain, label)
SETTINGS index_granularity = 8192
COMMENT 'Calls into verifiers per day, with the bridge they serve and the precompiles they used. On mainnet from block 23,272,871, where int_verifier_precompile_call starts'
