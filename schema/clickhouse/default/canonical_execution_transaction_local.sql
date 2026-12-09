CREATE TABLE default.canonical_execution_transaction_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt64 COMMENT 'The block number' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt64 COMMENT 'The transaction index' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'The transaction hash' CODEC(ZSTD(1)),
    `nonce` UInt64 COMMENT 'The transaction nonce' CODEC(ZSTD(1)),
    `from_address` String COMMENT 'The transaction from address' CODEC(ZSTD(1)),
    `to_address` Nullable(String) COMMENT 'The transaction to address' CODEC(ZSTD(1)),
    `value` UInt256 COMMENT 'The transaction value in wei' CODEC(ZSTD(1)),
    `input` Nullable(String) COMMENT 'The transaction input in hex' CODEC(ZSTD(1)),
    `gas_limit` UInt64 COMMENT 'The transaction gas limit' CODEC(ZSTD(1)),
    `gas_used` UInt64 COMMENT 'The transaction gas used, as the receipt charges it, which is not the sum of the EIP-8037 dimensions in canonical_execution_transaction_gas. The block\\'s gas_used is the larger of the two sums over its transactions, so the block and its transactions no longer add up either' CODEC(ZSTD(1)),
    `gas_price` UInt128 COMMENT 'The transaction gas price' CODEC(ZSTD(1)),
    `transaction_type` UInt8 COMMENT 'The transaction type' CODEC(ZSTD(1)),
    `max_priority_fee_per_gas` UInt64 COMMENT 'The transaction max priority fee per gas' CODEC(ZSTD(1)),
    `max_fee_per_gas` UInt64 COMMENT 'The transaction max fee per gas' CODEC(ZSTD(1)),
    `success` Bool COMMENT 'The transaction success' CODEC(ZSTD(1)),
    `n_input_bytes` UInt32 COMMENT 'The transaction input bytes' CODEC(ZSTD(1)),
    `n_input_zero_bytes` UInt32 COMMENT 'The transaction input zero bytes' CODEC(ZSTD(1)),
    `n_input_nonzero_bytes` UInt32 COMMENT 'The transaction input nonzero bytes' CODEC(ZSTD(1)),
    `meta_network_name` LowCardinality(String) COMMENT 'Ethereum network name',
    `max_priority_fee_per_gas_value` Nullable(UInt64) COMMENT 'The transaction max priority fee per gas. Null on a transaction type that signs a gas price instead, which is types 0 and 1. Supersedes max_priority_fee_per_gas, which cannot tell that from a tip of zero' CODEC(ZSTD(1)),
    `max_fee_per_gas_value` Nullable(UInt64) COMMENT 'The transaction max fee per gas. Null on a transaction type that signs a gas price instead, which is types 0 and 1. Supersedes max_fee_per_gas, which cannot tell that from a cap of zero' CODEC(ZSTD(1)),
    `max_fee_per_blob_gas` Nullable(UInt64) COMMENT 'The transaction max fee per blob gas (EIP-4844). Null on a transaction that carries no blobs' CODEC(ZSTD(1)),
    `blob_versioned_hashes` Array(FixedString(66)) COMMENT 'The versioned hash of each blob the transaction carries (EIP-4844)' CODEC(ZSTD(1)),
    `authorization_chain_ids` Array(UInt256) COMMENT 'The chain ID of each EIP-7702 authorization in a set code transaction' CODEC(ZSTD(1)),
    `authorization_addresses` Array(FixedString(42)) COMMENT 'The address each EIP-7702 authorization delegates its authority\\'s code to' CODEC(ZSTD(1)),
    `authorization_nonces` Array(UInt64) COMMENT 'The authority nonce of each EIP-7702 authorization' CODEC(ZSTD(1)),
    `authorization_authorities` Array(String) COMMENT 'The account that signed each EIP-7702 authorization, recovered from its signature. Empty when the signature does not recover, which the protocol ignores rather than rejecting the transaction for' CODEC(ZSTD(1)),
    `n_access_list_addresses` Nullable(UInt32) COMMENT 'The number of addresses in the transaction\\'s EIP-2930 access list. Null on a transaction type that signs no access list, which is type 0, and zero on a typed transaction that signs an empty one' CODEC(ZSTD(1)),
    `access_list_addresses` Array(FixedString(42)) COMMENT 'The addresses of the transaction\\'s EIP-2930 access list, in order' CODEC(ZSTD(1)),
    `access_list_storage_key_counts` Array(UInt32) COMMENT 'How many storage keys each address of the access list claims, in the same order as access_list_addresses' CODEC(ZSTD(1)),
    `access_list_storage_keys` Array(FixedString(66)) COMMENT 'The storage keys of the transaction\\'s EIP-2930 access list, belonging to the addresses in order: the first access_list_storage_key_counts[1] of them to the first address, and so on' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/default/canonical_execution_transaction_local', '{replica}', updated_date_time)
PARTITION BY (meta_network_name, intDiv(block_number, 5000000))
ORDER BY (meta_network_name, block_number, transaction_hash)
SETTINGS index_granularity = 8192
COMMENT 'Contains canonical execution transaction data.'
