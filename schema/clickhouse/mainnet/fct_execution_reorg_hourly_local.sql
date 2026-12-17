CREATE TABLE mainnet.fct_execution_reorg_hourly_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `hour_start_date_time` DateTime COMMENT 'Start of the hour of the reorg\\'s first orphaned block' CODEC(DoubleDelta, ZSTD(1)),
    `depth` UInt16 COMMENT 'Heights the orphaned branch spans, following parent hashes' CODEC(ZSTD(1)),
    `reorg_count` UInt32 COMMENT 'Number of execution reorgs of this depth' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_execution_reorg_hourly_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(hour_start_date_time)
ORDER BY (hour_start_date_time, depth)
SETTINGS index_granularity = 8192
COMMENT 'Hourly execution reorg counts by depth, from the orphaned blocks in fct_execution_block. A reorg is a block seen at head that lost its height, with the blocks built on it. That includes a payload replaced without a beacon reorg, such as a canonical beacon block whose payload the next slot rebuilt at the same height (hoodi block 4,230,583), so it can exceed fct_reorg_hourly for the same period'
