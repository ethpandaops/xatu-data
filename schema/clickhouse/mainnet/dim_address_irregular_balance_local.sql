CREATE TABLE mainnet.dim_address_irregular_balance_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `address` String COMMENT 'Address, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block that set the balance' CODEC(ZSTD(1)),
    `balance` UInt256 COMMENT 'Balance in wei the block left the address with' CODEC(ZSTD(1)),
    `cause` LowCardinality(String) COMMENT 'genesis: the genesis allocation. dao_fork: mainnet\\'s DAO fork emptied the account' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/dim_address_irregular_balance_local', '{replica}', updated_date_time)
ORDER BY (address, block_number)
SETTINGS index_granularity = 8192
COMMENT 'Balances the chain set without a transaction, so no balance diff records them'
