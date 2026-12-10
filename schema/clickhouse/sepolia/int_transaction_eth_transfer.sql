CREATE TABLE sepolia.int_transaction_eth_transfer
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt64 COMMENT 'The block number' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime64(3) COMMENT 'The block timestamp' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'The transaction index in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'The transaction hash' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'The log index in the block' CODEC(ZSTD(1)),
    `sender` String COMMENT 'The address the ETH left, lower-case hex' CODEC(ZSTD(1)),
    `recipient` String COMMENT 'The address the ETH reached, lower-case hex' CODEC(ZSTD(1)),
    `value` UInt256 COMMENT 'ETH moved, in wei' CODEC(ZSTD(1))
)
ENGINE = Distributed('{cluster}', 'sepolia', 'int_transaction_eth_transfer_local', cityHash64(block_number))
COMMENT 'One row per EIP-7708 ETH Transfer log'
