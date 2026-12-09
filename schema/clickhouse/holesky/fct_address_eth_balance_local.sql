CREATE TABLE holesky.fct_address_eth_balance_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `as_of_block_number` UInt32 COMMENT 'Block the balance is as of' CODEC(DoubleDelta, ZSTD(1)),
    `address` String COMMENT 'Address, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `last_diff_block_number` UInt32 COMMENT 'Block of the last transaction that changed the balance, 0 if none' CODEC(ZSTD(1)),
    `balance` UInt256 COMMENT 'Balance in wei, including withdrawals' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_address_eth_balance_local', '{replica}', updated_date_time)
ORDER BY address
SETTINGS index_granularity = 8192
COMMENT 'Current ETH balance of every address holding at least 10 ETH, recomputed hourly. Addresses that fell below 10 ETH keep a row with their new balance. Misses genesis allocations and pre-merge block rewards for addresses that have not transacted since'
