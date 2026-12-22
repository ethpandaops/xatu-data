CREATE TABLE mainnet.fct_block_first_seen_at_epoch_start_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `slot` UInt32 COMMENT 'The first slot of the epoch' CODEC(DoubleDelta, ZSTD(1)),
    `slot_start_date_time` DateTime COMMENT 'The wall clock time when the slot started' CODEC(DoubleDelta, ZSTD(1)),
    `epoch` UInt32 COMMENT 'The epoch number containing the slot' CODEC(DoubleDelta, ZSTD(1)),
    `epoch_start_date_time` DateTime COMMENT 'The wall clock time when the epoch started' CODEC(DoubleDelta, ZSTD(1)),
    `block_root` String COMMENT 'The beacon block root' CODEC(ZSTD(1)),
    `proposer_validator_index` UInt32 COMMENT 'Validator scheduled to propose the slot' CODEC(ZSTD(1)),
    `operator_organisation` LowCardinality(String) COMMENT 'Organisation that runs the validator keys, from dim_validator_attribution as of the epoch, unknown when not attributed',
    `proposal_status` LowCardinality(String) COMMENT 'canonical or orphaned',
    `node_count` UInt32 COMMENT 'Beacon nodes whose first event for the block was block_gossip' CODEC(ZSTD(1)),
    `first_seen_p50_ms` UInt32 COMMENT 'Median across those nodes of when they first saw the block, in milliseconds from slot start' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_block_first_seen_at_epoch_start_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(slot_start_date_time)
ORDER BY (slot_start_date_time, block_root)
SETTINGS deduplicate_merge_projection_mode = 'rebuild', index_granularity = 8192
COMMENT 'When the block at the first slot of each epoch reached beacon nodes, for canonical and orphaned blocks that at least one node first saw through block_gossip, with who proposed it. fct_block_first_seen_histogram_by_slot_in_epoch_daily counts the same times by day. Attribution includes Stakalytics data (pintail.xyz/staking, CC BY 4.0)'
