CREATE TABLE sepolia.fct_slot_payload_outcome_by_slot_in_epoch_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'Start of the UTC day' CODEC(DoubleDelta, ZSTD(1)),
    `slot_in_epoch` UInt8 COMMENT 'Zero-based slot offset within the epoch' CODEC(ZSTD(1)),
    `slot_count` UInt32 COMMENT 'Scheduled proposals: block_count + orphaned_block_count + missed_slot_count' CODEC(ZSTD(1)),
    `block_count` UInt32 COMMENT 'Proposals whose block made the finalized chain' CODEC(ZSTD(1)),
    `orphaned_block_count` UInt32 COMMENT 'Proposals whose block was seen but did not make the finalized chain' CODEC(ZSTD(1)),
    `missed_slot_count` UInt32 COMMENT 'Proposals where no block was seen' CODEC(ZSTD(1)),
    `full_payload_count` UInt32 COMMENT 'Canonical blocks whose execution payload was delivered. Every canonical block before Gloas is full' CODEC(ZSTD(1)),
    `empty_payload_count` UInt32 COMMENT 'Canonical blocks the next canonical block built on without their payload. Gloas (ePBS) only' CODEC(ZSTD(1)),
    `unknown_payload_count` UInt32 COMMENT 'Canonical Gloas blocks without a canonical bid or successor to judge them by' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_slot_payload_outcome_by_slot_in_epoch_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(day_start_date)
ORDER BY (day_start_date, slot_in_epoch)
SETTINGS deduplicate_merge_projection_mode = 'rebuild', index_granularity = 8192
COMMENT 'Daily outcomes of scheduled block proposals at each of the 32 slot positions of the epoch, from fct_slot_payload_outcome: canonical, orphaned and missed proposals, and for canonical blocks whether the payload was full, empty or unknown. full_payload_count + empty_payload_count + unknown_payload_count = block_count'
