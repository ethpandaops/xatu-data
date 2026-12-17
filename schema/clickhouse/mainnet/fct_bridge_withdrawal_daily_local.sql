CREATE TABLE mainnet.fct_bridge_withdrawal_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'Chain the withdrawals leave, such as op_mainnet, base, arbitrum_one or lighter' CODEC(ZSTD(1)),
    `proven_count` Nullable(UInt32) COMMENT 'Withdrawals first proven on the day. Null for chains without a proof step on L1' CODEC(ZSTD(1)),
    `finalized_count` UInt32 COMMENT 'Withdrawals finalized on the day, or executed for Arbitrum chains and paid out for Lighter' CODEC(ZSTD(1)),
    `finalized_value` UInt256 COMMENT 'ETH in wei those withdrawals sent. For OP Stack chains the decoded value of withdrawals whose call succeeded, which is missing for withdrawals proven before the data starts' CODEC(ZSTD(1)),
    `open_count` Nullable(UInt32) COMMENT 'Withdrawals proven and not finalized at the end of the day' CODEC(ZSTD(1)),
    `open_past_window_count` Nullable(UInt32) COMMENT 'Open withdrawals at the end of the day that could have been finalized: latest proof older than the proof maturity delay in force then and its game resolved for the defender more than the finality delay before. Disjoint from reproving_count' CODEC(ZSTD(1)),
    `reproving_count` Nullable(UInt32) COMMENT 'Open withdrawals at the end of the day whose latest proof could no longer finalize them: its factory or L2OutputOracle retired or never listed, or its game retired or blacklisted' CODEC(ZSTD(1)),
    `not_sent_count` Nullable(UInt32) COMMENT 'Withdrawals first proven on the day that two L2 endpoints agree were never sent. OP Mainnet only' CODEC(ZSTD(1)),
    `hash_mismatch_count` Nullable(UInt32) COMMENT 'Withdrawals first proven on the day whose decoded withdrawal does not re-hash to its hash' CODEC(ZSTD(1)),
    `p50_proof_to_finalization_seconds` Nullable(UInt32) COMMENT 'Median seconds from the proof a finalization used to the finalization, over the day\\'s finalizations' CODEC(ZSTD(1)),
    `p90_proof_to_finalization_seconds` Nullable(UInt32) COMMENT '90th percentile of the same, over the day\\'s finalizations' CODEC(ZSTD(1)),
    `p50_proof_to_finalization_seconds_30d` Nullable(UInt32) COMMENT 'Median of the same over the finalizations in the 30 days ending on the day' CODEC(ZSTD(1)),
    `p90_proof_to_finalization_seconds_30d` Nullable(UInt32) COMMENT '90th percentile of the same over the finalizations in the 30 days ending on the day' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_bridge_withdrawal_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY (day_start_date, chain)
SETTINGS index_granularity = 8192
COMMENT 'Withdrawals per day and chain across the OP Stack, Arbitrum and Lighter bridges: proofs, finalizations, open withdrawals at the end of the day and time to finalize'
