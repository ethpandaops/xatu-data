CREATE TABLE holesky.fct_validator_consolidation_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `epoch` UInt32 COMMENT 'Last epoch snapshot of the day that was read: the day\\'s last epoch, or the latest one for today' CODEC(DoubleDelta, ZSTD(1)),
    `queued_count` UInt32 COMMENT 'Consolidations that joined the pending consolidation queue during the day' CODEC(ZSTD(1)),
    `queued_effective_balance` UInt64 COMMENT 'Effective balance of the queued consolidations\\' sources when they joined the queue, in Gwei: the consolidation churn they consumed' CODEC(ZSTD(1)),
    `processed_count` UInt32 COMMENT 'Consolidations that left the queue during the day (balance moved, or nothing for a slashed source)' CODEC(ZSTD(1)),
    `processed_effective_balance` UInt64 COMMENT 'Effective balance of the processed consolidations\\' sources just before processing, in Gwei, excluding slashed sources' CODEC(ZSTD(1)),
    `churn_wait_epochs_p50` Nullable(UInt32) COMMENT 'Median epochs from joining the queue to the source\\'s exit epoch, over consolidations queued during the day. Their balance moves 256 epochs after that. NULL when none were queued' CODEC(ZSTD(1)),
    `churn_wait_epochs_max` Nullable(UInt32) COMMENT 'Longest wait, in epochs, from joining the queue to the source\\'s exit epoch, over consolidations queued during the day. NULL when none were queued' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_validator_consolidation_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY day_start_date
SETTINGS index_granularity = 8192
COMMENT 'Daily EIP-7251 consolidations: what joined and left the pending consolidation queue, and how long the consolidation churn made them wait'
