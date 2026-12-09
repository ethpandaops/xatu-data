CREATE TABLE sepolia.int_address_eth_balance_last_diff
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `address` String COMMENT 'Address, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the last transaction that changed the balance' CODEC(ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of that block' CODEC(ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of that transaction in the block' CODEC(ZSTD(1)),
    `balance` UInt256 COMMENT 'Balance in wei after that transaction' CODEC(ZSTD(1))
)
ENGINE = Distributed('{cluster}', 'sepolia', 'int_address_eth_balance_last_diff_local', cityHash64(address))
COMMENT 'ETH balance of every address after the last transaction that changed it. Excludes withdrawals, genesis allocations, pre-merge block rewards and the DAO fork'
