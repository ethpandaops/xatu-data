CREATE TABLE sepolia.int_block_precompile_call_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt64 COMMENT 'The block number' CODEC(DoubleDelta, ZSTD(1)),
    `precompile_address` LowCardinality(String) COMMENT 'The precompile called, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `caller_address` String COMMENT 'The execution context that made the call: the first frame up the call tree not entered by DELEGATECALL or CALLCODE. Empty for calls made by the constructor of a contract-creation transaction that failed' CODEC(ZSTD(1)),
    `code_address` String COMMENT 'The contract whose code made the call, the target of the calling frame. Differs from caller_address under DELEGATECALL. For an EIP-7702 account it is the account, not its delegate. Empty for calls made by the constructor of a contract-creation transaction that failed' CODEC(ZSTD(1)),
    `call_count` UInt32 COMMENT 'Number of calls in the block, failed calls included' CODEC(ZSTD(1)),
    `transaction_count` UInt32 COMMENT 'Number of transactions in the block that made those calls' CODEC(ZSTD(1)),
    `first_transaction_hash` FixedString(66) COMMENT 'The first transaction in the block that made such a call' CODEC(ZSTD(1)),
    `gas` UInt64 COMMENT 'Gas used by the precompile in those calls' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_block_precompile_call_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 201600)
ORDER BY (precompile_address, caller_address, code_address, block_number)
SETTINGS index_granularity = 8192
COMMENT 'Calls to precompiles per block, precompile, execution context and calling code, including calls made inside a transaction. On mainnet from block 23,272,871 only: earlier blocks are missing, not zero'
