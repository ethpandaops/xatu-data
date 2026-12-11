CREATE TABLE mainnet.fct_builder_registry_hourly_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `hour_start_date_time` DateTime COMMENT 'The hour (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `snapshot_epoch` UInt32 COMMENT 'The first builder registry snapshot after the hour, the registry at its end' CODEC(ZSTD(1)),
    `builder_count` UInt32 COMMENT 'Builders in the registry' CODEC(ZSTD(1)),
    `active_builder_count` UInt32 COMMENT 'Active builders' CODEC(ZSTD(1)),
    `new_builder_count` UInt32 COMMENT 'Builders in the snapshot whose deposit epoch starts in the hour' CODEC(ZSTD(1)),
    `total_balance` UInt64 COMMENT 'Builder balances, in Gwei' CODEC(ZSTD(1)),
    `active_balance` UInt64 COMMENT 'Active builder balances, in Gwei' CODEC(ZSTD(1)),
    `deposit_count` UInt32 COMMENT 'EIP-8282 builder deposits, top-ups included, applied by the hour\\'s blocks' CODEC(ZSTD(1)),
    `deposit_amount` UInt64 COMMENT 'Builder deposit amounts, in Gwei' CODEC(ZSTD(1)),
    `exit_request_count` UInt32 COMMENT 'EIP-8282 builder exit requests applied by the hour\\'s blocks' CODEC(ZSTD(1)),
    `blocks_won` UInt32 COMMENT 'Canonical blocks won by a builder, self-builds left out' CODEC(ZSTD(1)),
    `winning_builder_count` UInt32 COMMENT 'Distinct builders that won a block' CODEC(ZSTD(1)),
    `won_bid_value` UInt128 COMMENT 'Sum of the winning builder bids, in wei' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_builder_registry_hourly_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(hour_start_date_time)
ORDER BY hour_start_date_time
SETTINGS index_granularity = 8192
COMMENT 'Gloas (ePBS): hourly builder registry, builder deposits and exits, and bids won'
