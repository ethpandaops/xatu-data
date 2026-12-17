CREATE TABLE holesky.int_rocketpool_network_balance_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `balances_block_number` UInt64 COMMENT 'Execution block the submitted balances were taken at' CODEC(DoubleDelta, ZSTD(1)),
    `total_eth_wei` UInt256 COMMENT 'ETH backing rETH, in wei' CODEC(ZSTD(1)),
    `staking_eth_wei` UInt256 COMMENT 'ETH staked by Rocket Pool validators, in wei' CODEC(ZSTD(1)),
    `reth_supply_wei` UInt256 COMMENT 'rETH supply, in wei' CODEC(ZSTD(1)),
    `share_rate` Float64 COMMENT 'ETH per rETH' CODEC(ZSTD(1)),
    `event_block_number` UInt64 COMMENT 'Execution block number the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `event_date_time` DateTime COMMENT 'Wall clock time of the block the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Execution transaction hash that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Log index of the event within the block' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_rocketpool_network_balance_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(event_date_time)
ORDER BY (event_block_number, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Rocket Pool network balances the oracle DAO submitted, from the BalancesUpdated events of every RocketNetworkBalances version, with the rETH rate'
