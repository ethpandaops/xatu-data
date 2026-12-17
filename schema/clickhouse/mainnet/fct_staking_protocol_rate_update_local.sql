CREATE TABLE mainnet.fct_staking_protocol_rate_update_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `event_date_time` DateTime COMMENT 'Wall clock time of the block the rate was updated in' CODEC(DoubleDelta, ZSTD(1)),
    `protocol` LowCardinality(String) COMMENT 'Staking protocol: lido, etherfi, cbeth or rocketpool',
    `token` LowCardinality(String) COMMENT 'The protocol token: steth, eeth, cbeth or reth',
    `share_rate` Float64 COMMENT 'ETH per share for the rebasing tokens, which equals ETH per wrapped token (wstETH for steth, weETH for eeth), and ETH per token for cbeth and reth' CODEC(ZSTD(1)),
    `total_pooled_ether_wei` Nullable(UInt256) COMMENT 'ETH backing the token after the update, in wei. NULL when the protocol publishes only the rate (cbeth)' CODEC(ZSTD(1)),
    `total_shares` Nullable(UInt256) COMMENT 'Shares (steth, eeth) or tokens (reth) outstanding after the update, in 18-decimal units. NULL when the protocol publishes only the rate (cbeth)' CODEC(ZSTD(1)),
    `apr` Nullable(Float64) COMMENT 'Annualised change of the rate since the protocol\\'s previous update. 0.03 is 3%. For lido, the APR the oracle report states over its own period. NULL for the first update' CODEC(ZSTD(1)),
    `event_block_number` UInt64 COMMENT 'Execution block number the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Execution transaction hash that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Log index of the event within the block' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_staking_protocol_rate_update_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(event_date_time)
ORDER BY (event_date_time, protocol, event_block_number, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Exchange rate updates of every staking protocol: Lido oracle reports, ether.fi rebases, cbETH oracle updates and Rocket Pool balance submissions'
