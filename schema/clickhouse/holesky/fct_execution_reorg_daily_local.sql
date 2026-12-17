CREATE TABLE holesky.fct_execution_reorg_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'Day of the reorg\\'s first orphaned block' CODEC(DoubleDelta, ZSTD(1)),
    `depth` UInt16 COMMENT 'Heights the orphaned branch spans, following parent hashes' CODEC(ZSTD(1)),
    `reorg_count` UInt32 COMMENT 'Number of execution reorgs of this depth' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_execution_reorg_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY (day_start_date, depth)
SETTINGS index_granularity = 8192
COMMENT 'Daily execution reorg counts by depth, from the orphaned blocks in fct_execution_block. A reorg is a block seen at head that lost its height, with the blocks built on it. That includes a payload replaced without a beacon reorg, such as a canonical beacon block whose payload the next slot rebuilt at the same height (hoodi block 4,230,583), so it can exceed fct_reorg_daily for the same period'
