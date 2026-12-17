CREATE TABLE holesky.int_lighter_deposit_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'Chain the deposit goes to: lighter' CODEC(ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the Deposit event' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that made the deposit' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the Deposit event in the block' CODEC(ZSTD(1)),
    `rollup` String COMMENT 'Lighter rollup contract that emitted the event, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `from_address` Nullable(String) COMMENT 'Account that sent the funds, from the priority request queued with the deposit' CODEC(ZSTD(1)),
    `to_address` String COMMENT 'L1 address of the receiving Lighter account, zero for system accounts' CODEC(ZSTD(1)),
    `account_index` UInt64 COMMENT 'Index of the receiving Lighter account' CODEC(ZSTD(1)),
    `asset_index` UInt16 COMMENT 'Lighter asset index: 1 is ETH, 3 is USDC' CODEC(ZSTD(1)),
    `route_type` Nullable(UInt8) COMMENT 'Where the deposit is credited, 0 for perpetuals, null before the event carried it' CODEC(ZSTD(1)),
    `base_amount` UInt128 COMMENT 'Amount as emitted, in ticks of the asset' CODEC(ZSTD(1)),
    `token_address` Nullable(String) COMMENT 'ERC-20 token deposited, null for ETH' CODEC(ZSTD(1)),
    `amount` Nullable(UInt256) COMMENT 'Amount in the token\\'s smallest unit, or wei for ETH' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_lighter_deposit_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (chain, block_number, transaction_hash, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Every deposit into the Lighter rollup contract on L1'
