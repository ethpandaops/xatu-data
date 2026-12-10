CREATE TABLE sepolia.int_transaction_authorization_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt64 COMMENT 'The block number' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'The transaction index in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'The transaction hash' CODEC(ZSTD(1)),
    `authorization_index` UInt32 COMMENT 'The authorisation\\'s position in the transaction\\'s list' CODEC(ZSTD(1)),
    `authority` String COMMENT 'The account the authorisation delegates, lower-case hex' CODEC(ZSTD(1)),
    `delegate` String COMMENT 'The contract the account delegates to, lower-case hex, the zero address to clear' CODEC(ZSTD(1)),
    `chain_id` UInt256 COMMENT 'The authorisation\\'s chain id, 0 for any chain' CODEC(ZSTD(1)),
    `nonce` UInt64 COMMENT 'The authority nonce the authorisation is valid for' CODEC(ZSTD(1)),
    `is_clear` Bool COMMENT 'The authorisation clears the delegation' CODEC(ZSTD(1)),
    `transaction_success` Bool COMMENT 'The transaction succeeded' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_transaction_authorization_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 201600)
ORDER BY (block_number, transaction_hash, authorization_index)
SETTINGS index_granularity = 8192
COMMENT 'One row per EIP-7702 authorisation signed into a type-4 transaction'
