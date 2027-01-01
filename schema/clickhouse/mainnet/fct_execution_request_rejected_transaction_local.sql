CREATE TABLE mainnet.fct_execution_request_rejected_transaction_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `slot_start_date_time` DateTime COMMENT 'Wall clock time when the slot of the beacon block with the request started' CODEC(DoubleDelta, ZSTD(1)),
    `request_type` LowCardinality(String) COMMENT 'exit_request, withdrawal_request, switch_to_compounding or consolidation, as in fct_execution_request_outcome' CODEC(ZSTD(1)),
    `position_in_block` UInt32 COMMENT 'Position of the request among the block\\'s requests of its kind, as in fct_execution_request_outcome' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt64 COMMENT 'Execution block of the transaction. The request waits in the contract\\'s queue, so the block that passes it to the beacon chain can come later' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'The transaction that sent the request' CODEC(ZSTD(1)),
    `from_address` String COMMENT 'The account that signed the transaction, lowercase. It differs from the request\\'s source address when that is a contract the account called' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_execution_request_rejected_transaction_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(slot_start_date_time)
ORDER BY (slot_start_date_time, request_type, position_in_block)
SETTINGS index_granularity = 8192
COMMENT 'The transaction behind each withdrawal (EIP-7002) and consolidation (EIP-7251) request the beacon chain rejected'
