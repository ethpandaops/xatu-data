CREATE TABLE mainnet.fct_bridge_proof_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'Chain the claims are about, such as op_mainnet, base, arbitrum_one or lighter. Games of a shared factory sit under its first chain' CODEC(ZSTD(1)),
    `kind` LowCardinality(String) COMMENT 'dispute_game (OP Stack), assertion (Arbitrum) or lighter_batch' CODEC(ZSTD(1)),
    `shared_with` Array(LowCardinality(String)) COMMENT 'Other chains the claims also secure, such as unichain for the shared OP Mainnet factory' CODEC(ZSTD(1)),
    `created_count` UInt32 COMMENT 'Games created, assertions made or batches committed on the day' CODEC(ZSTD(1)),
    `contested_count` UInt32 COMMENT 'Of those, games with at least one move or assertions with a rival sibling, as of the latest run. Always 0 for Lighter batches' CODEC(ZSTD(1)),
    `open_count` UInt32 COMMENT 'Claims created by the end of the day and not resolved then' CODEC(ZSTD(1)),
    `resolved_for_count` UInt32 COMMENT 'Claims resolved for the proposer on the day: defender_wins, confirmed, or batches verified' CODEC(ZSTD(1)),
    `resolved_against_count` UInt32 COMMENT 'Claims resolved against the proposer on the day: challenger_wins, rejected, or batches reverted before verification' CODEC(ZSTD(1)),
    `p50_gap_seconds` Nullable(UInt32) COMMENT 'Median seconds between consecutive creations, for the creations on the day, each measured from the previous creation even on an earlier day' CODEC(ZSTD(1)),
    `max_gap_seconds` Nullable(UInt32) COMMENT 'Longest of those gaps' CODEC(ZSTD(1)),
    `latest_created_date_time` Nullable(DateTime) COMMENT 'Time of the last creation on the day' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_bridge_proof_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY (day_start_date, chain, kind)
SETTINGS index_granularity = 8192
COMMENT 'State claims per day, chain and kind: OP Stack dispute games, Arbitrum assertions and Lighter batches, with how many were contested, resolved each way and still open'
