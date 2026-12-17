CREATE TABLE sepolia.int_rocketpool_reth_event_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `event_name` LowCardinality(String) COMMENT 'minted (ETH deposited for rETH) or burned (rETH burned for ETH)',
    `account` String COMMENT 'Address the rETH was minted to or burned from, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `reth_amount_wei` UInt256 COMMENT 'rETH minted or burned, in wei' CODEC(ZSTD(1)),
    `eth_amount_wei` UInt256 COMMENT 'ETH deposited or paid out, in wei' CODEC(ZSTD(1)),
    `event_block_number` UInt64 COMMENT 'Execution block number the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `event_date_time` DateTime COMMENT 'Wall clock time of the block the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Execution transaction hash that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Log index of the event within the block' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_rocketpool_reth_event_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(event_date_time)
ORDER BY (event_block_number, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Rocket Pool rETH mints and burns, from the TokensMinted and TokensBurned events of the rETH token'
