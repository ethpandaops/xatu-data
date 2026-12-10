CREATE TABLE mainnet.int_block_access_list_read_coverage_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt64 COMMENT 'The block number' CODEC(DoubleDelta, ZSTD(1)),
    `bal_storage_read_count` UInt32 COMMENT 'Storage reads the block access list declares' CODEC(ZSTD(1)),
    `traced_read_count` UInt32 COMMENT 'Declared reads the prestate tracer lists for the block' CODEC(ZSTD(1)),
    `system_contract_read_count` UInt32 COMMENT 'Untraced declared reads of the EIP-2935, EIP-4788, EIP-7002, EIP-7251 and EIP-8282 system contracts' CODEC(ZSTD(1)),
    `created_account_read_count` UInt32 COMMENT 'Untraced declared reads of an account that got code in the block' CODEC(ZSTD(1)),
    `untraced_account_read_count` UInt32 COMMENT 'Declared reads of an account the tracer lists no slot of' CODEC(ZSTD(1)),
    `unmatched_read_count` UInt32 COMMENT 'Declared reads of an account the tracer lists, at a slot it does not, the candidates for reads nothing performed' CODEC(ZSTD(1)),
    `unmatched_read_addresses` Array(String) COMMENT 'Up to 20 addresses with unmatched reads, sorted' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_block_access_list_read_coverage_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 201600)
ORDER BY block_number
SETTINGS index_granularity = 8192
COMMENT 'Per-block EIP-7928 storage reads declared in the block access list against the slots the transactions touched'
