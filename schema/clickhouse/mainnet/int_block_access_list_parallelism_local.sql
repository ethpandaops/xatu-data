CREATE TABLE mainnet.int_block_access_list_parallelism_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt64 COMMENT 'The block number' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime64(3) COMMENT 'The block timestamp' CODEC(DoubleDelta, ZSTD(1)),
    `gas_limit` UInt64 COMMENT 'The block gas limit' CODEC(ZSTD(1)),
    `gas_used` UInt64 COMMENT 'The block gas used' CODEC(ZSTD(1)),
    `transaction_count` UInt32 COMMENT 'Transactions in the block' CODEC(ZSTD(1)),
    `account_count` UInt32 COMMENT 'Distinct addresses in the BAL, changed or only touched' CODEC(ZSTD(1)),
    `storage_slot_changed_count` UInt32 COMMENT 'Distinct storage slots the BAL records a change for' CODEC(ZSTD(1)),
    `storage_read_count` UInt32 COMMENT 'Storage slots the BAL records as only read' CODEC(ZSTD(1)),
    `storage_change_count` UInt32 COMMENT 'Storage change records, one per slot and block access index' CODEC(ZSTD(1)),
    `balance_change_count` UInt32 COMMENT 'Balance change records' CODEC(ZSTD(1)),
    `nonce_change_count` UInt32 COMMENT 'Nonce change records' CODEC(ZSTD(1)),
    `code_change_count` UInt32 COMMENT 'Code change records' CODEC(ZSTD(1)),
    `bal_items` UInt32 COMMENT 'Addresses plus storage keys, the quantity EIP-7928 caps at gas_limit / 2000' CODEC(ZSTD(1)),
    `bal_item_limit` UInt64 COMMENT 'gas_limit / 2000, the EIP-7928 cap on bal_items' CODEC(ZSTD(1)),
    `bal_item_limit_used` Float64 COMMENT 'bal_items / bal_item_limit' CODEC(ZSTD(1)),
    `dependent_transaction_count` UInt32 COMMENT 'Transactions that write a key an earlier transaction of the block wrote, the coinbase balance left out' CODEC(ZSTD(1)),
    `independent_transaction_share` Float64 COMMENT 'Share of transactions with no write-write conflict with an earlier one, an upper bound because BAL reads are not tied to a transaction' CODEC(ZSTD(1)),
    `cross_sender_dependent_transaction_count` UInt32 COMMENT 'Dependent transactions, leaving out each transaction\\'s writes to its own sender\\'s nonce and balance' CODEC(ZSTD(1)),
    `cross_sender_independent_transaction_share` Float64 COMMENT 'Share of transactions with no write-write conflict with an earlier one, own-sender nonce and balance writes left out' CODEC(ZSTD(1)),
    `hottest_key_writer_count` UInt32 COMMENT 'Most transactions that wrote the same key' CODEC(ZSTD(1)),
    `hottest_storage_key_writer_count` UInt32 COMMENT 'Most transactions that wrote the same storage slot' CODEC(ZSTD(1)),
    `max_transaction_gas_used` UInt64 COMMENT 'Execution gas, before refunds, the largest transaction used, its receipt gas when its trace reported no EIP-8037 split' CODEC(ZSTD(1)),
    `critical_path_share` Float64 COMMENT 'Largest transaction\\'s share of the transactions\\' execution gas, so 1 / critical_path_share caps parallel speedup' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_block_access_list_parallelism_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 201600)
ORDER BY block_number
SETTINGS index_granularity = 8192
COMMENT 'Per-block EIP-7928 block access list size against its cap, write conflicts between transactions and the critical path'
