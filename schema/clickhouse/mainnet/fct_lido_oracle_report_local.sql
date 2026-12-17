CREATE TABLE mainnet.fct_lido_oracle_report_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `report_date_time` DateTime COMMENT 'Reference time of the accounting oracle report' CODEC(DoubleDelta, ZSTD(1)),
    `time_elapsed_seconds` UInt64 COMMENT 'Seconds since the previous report' CODEC(ZSTD(1)),
    `pre_total_pooled_ether_wei` UInt256 COMMENT 'ETH backing stETH before the report, in wei' CODEC(ZSTD(1)),
    `pre_total_shares` UInt256 COMMENT 'stETH shares before the report' CODEC(ZSTD(1)),
    `post_total_pooled_ether_wei` UInt256 COMMENT 'ETH backing stETH after the report, in wei' CODEC(ZSTD(1)),
    `post_total_shares` UInt256 COMMENT 'stETH shares after the report' CODEC(ZSTD(1)),
    `shares_minted_as_fees` UInt256 COMMENT 'Shares minted to the treasury and node operators as fees' CODEC(ZSTD(1)),
    `pre_cl_balance_wei` UInt256 COMMENT 'Principal consensus layer balance: the balance and pending balance at the previous report plus deposits since, in wei' CODEC(ZSTD(1)),
    `post_cl_balance_wei` UInt256 COMMENT 'Consensus layer balance and pending balance of Lido validators at this report, in wei' CODEC(ZSTD(1)),
    `withdrawals_withdrawn_wei` UInt256 COMMENT 'ETH moved from the withdrawal vault, in wei' CODEC(ZSTD(1)),
    `el_rewards_withdrawn_wei` UInt256 COMMENT 'Execution layer rewards moved from the rewards vault, in wei' CODEC(ZSTD(1)),
    `post_buffered_ether_wei` UInt256 COMMENT 'ETH buffered in the Lido contract after the report, in wei' CODEC(ZSTD(1)),
    `share_rate` Float64 COMMENT 'ETH per stETH share after the report' CODEC(ZSTD(1)),
    `apr` Float64 COMMENT 'Annualised growth of the share rate over the report period, the APR stETH holders earned net of fees. 0.03 is 3%' CODEC(ZSTD(1)),
    `event_block_number` UInt64 COMMENT 'Execution block number of the report' CODEC(DoubleDelta, ZSTD(1)),
    `event_date_time` DateTime COMMENT 'Wall clock time of the block of the report' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Execution transaction hash of the report' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Log index of the TokenRebased event within the block' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_lido_oracle_report_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(report_date_time)
ORDER BY report_date_time
SETTINGS index_granularity = 8192
COMMENT 'Lido accounting oracle reports: stETH supply and backing before and after each rebase, rewards moved, the share rate and APR. From the TokenRebased and ETHDistributed events of the Lido contract, emitted since the Lido V2 upgrade in May 2023'
