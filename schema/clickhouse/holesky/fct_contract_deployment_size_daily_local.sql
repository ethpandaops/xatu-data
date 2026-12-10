CREATE TABLE holesky.fct_contract_deployment_size_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `deployment_count` UInt32 COMMENT 'Contracts deployed' CODEC(ZSTD(1)),
    `factory_deployment_count` UInt32 COMMENT 'Contracts deployed by another contract' CODEC(ZSTD(1)),
    `above_24kib_count` UInt32 COMMENT 'Contracts with more than 24,576 code bytes, the limit before EIP-7954' CODEC(ZSTD(1)),
    `above_48kib_initcode_count` UInt32 COMMENT 'Deployments with more than 49,152 initcode bytes, the limit before EIP-7954' CODEC(ZSTD(1)),
    `code_bytes` UInt64 COMMENT 'Code bytes deployed' CODEC(ZSTD(1)),
    `p50_code_bytes` UInt64 COMMENT 'Median code bytes per contract' CODEC(ZSTD(1)),
    `p95_code_bytes` UInt64 COMMENT '95th percentile code bytes per contract' CODEC(ZSTD(1)),
    `max_code_bytes` UInt64 COMMENT 'Largest contract in code bytes' CODEC(ZSTD(1)),
    `max_init_code_bytes` UInt64 COMMENT 'Largest initcode in bytes' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_contract_deployment_size_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY day_start_date
SETTINGS index_granularity = 8192
COMMENT 'Daily contract deployments by code size, against the EIP-7954 limits'
