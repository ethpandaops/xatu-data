CREATE TABLE sepolia.int_etherfi_liquifier_deposit_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `account` String COMMENT 'Address that deposited, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `eeth_amount_wei` UInt256 COMMENT 'eETH minted for the deposit, in wei, one ETH each' CODEC(ZSTD(1)),
    `from_token` String COMMENT 'Token deposited, lowercase 0x-prefixed, such as stETH 0xae7ab96520de3a18e5e111b5eaab095312d7fe84' CODEC(ZSTD(1)),
    `is_restaked` Bool COMMENT 'Whether the Liquifier restaked the deposited token',
    `event_block_number` UInt64 COMMENT 'Execution block number the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `event_date_time` DateTime COMMENT 'Wall clock time of the block the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Execution transaction hash that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Log index of the event within the block' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_etherfi_liquifier_deposit_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(event_date_time)
ORDER BY (event_block_number, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Staking tokens deposited into ether.fi through its Liquifier for eETH, from Liquified events'
