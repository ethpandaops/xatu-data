CREATE TABLE mainnet.fct_block_import_by_slot_in_epoch_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'Start of the UTC day' CODEC(DoubleDelta, ZSTD(1)),
    `slot_in_epoch_group` LowCardinality(String) COMMENT 'Slot position within the epoch: 0, 1 or 2-31',
    `consensus_client` LowCardinality(String) COMMENT 'Consensus client of the receiving Xatu node, with tysm counted as prysm',
    `observation_count` UInt32 COMMENT 'Node observations: one node seeing one canonical block arrive through block_gossip and later as head' CODEC(ZSTD(1)),
    `block_to_head_p50_ms` Nullable(Int32) COMMENT 'Median over the observations of the node\\'s head event minus its block_gossip arrival, in milliseconds. NULL when observation_count is 0' CODEC(ZSTD(1)),
    `new_payload_observation_count` UInt32 COMMENT 'Observations whose node also recorded a VALID engine_newPayload call for the block' CODEC(ZSTD(1)),
    `new_payload_p50_ms` Nullable(UInt32) COMMENT 'Median engine_newPayload duration over those observations, in milliseconds. NULL when there are none' CODEC(ZSTD(1)),
    `split_observation_count` UInt32 COMMENT 'Observations with a newPayload call for a pre-Gloas block, where the call sits between arrival and head' CODEC(ZSTD(1)),
    `arrival_to_new_payload_p50_ms` Nullable(Int32) COMMENT 'Median over those of the newPayload request minus the block_gossip arrival, in milliseconds. NULL when there are none' CODEC(ZSTD(1)),
    `new_payload_to_head_p50_ms` Nullable(Int32) COMMENT 'Median over those of the head event minus the end of the newPayload call, in milliseconds. NULL when there are none' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_block_import_by_slot_in_epoch_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(day_start_date)
ORDER BY (day_start_date, slot_in_epoch_group, consensus_client)
SETTINGS deduplicate_merge_projection_mode = 'rebuild', index_granularity = 8192
COMMENT 'Daily import times of canonical blocks on Xatu nodes at slot 0, slot 1 and slots 2-31 of the epoch, per receiving consensus client: block_gossip arrival to head, and where the node records engine_newPayload, its duration and, before Gloas, the time on either side of it. grandine and silver are left out, as their block_gossip fires at or after import, and so are teku and lighthouse for Gloas blocks, whose head events do not mark import. Percentiles cannot be combined across days. A key that no longer has observations on a day keeps a row of zeros'
