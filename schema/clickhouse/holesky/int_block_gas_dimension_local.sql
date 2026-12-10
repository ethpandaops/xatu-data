CREATE TABLE holesky.int_block_gas_dimension_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt64 COMMENT 'The block number' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime64(3) COMMENT 'The block timestamp' CODEC(DoubleDelta, ZSTD(1)),
    `gas_limit` UInt64 COMMENT 'The block gas limit' CODEC(ZSTD(1)),
    `gas_used` UInt64 COMMENT 'The block header gas_used, max(execution gas, state gas) after EIP-8037' CODEC(ZSTD(1)),
    `transaction_count` UInt32 COMMENT 'Transactions with a row in canonical_execution_transaction_gas' CODEC(ZSTD(1)),
    `split_transaction_count` UInt32 COMMENT 'Transactions that reported both EIP-8037 dimensions' CODEC(ZSTD(1)),
    `execution_gas_used` UInt64 COMMENT 'Sum of the transactions\\' execution dimension, before refunds' CODEC(ZSTD(1)),
    `state_gas_used` UInt64 COMMENT 'Sum of the transactions\\' state dimension, net of state refunds' CODEC(ZSTD(1)),
    `execution_gas_refund` UInt64 COMMENT 'Sum of the transactions\\' execution gas refunds' CODEC(ZSTD(1)),
    `receipt_gas_used` UInt64 COMMENT 'Sum of the gas the receipts charged, which is neither dimension' CODEC(ZSTD(1)),
    `max_transaction_state_gas_used` UInt64 COMMENT 'Largest state dimension of one transaction' CODEC(ZSTD(1)),
    `bottleneck` LowCardinality(String) COMMENT 'The dimension that set gas_used: execution or state, none when no transaction reported a split',
    `split_complete` Bool COMMENT 'Every transaction of the block reported both dimensions' CODEC(ZSTD(1)),
    `header_reconciles` Bool COMMENT 'The split is complete and gas_used = max(execution gas, state gas)' CODEC(ZSTD(1)),
    `execution_target_utilisation` Float64 COMMENT 'Execution gas / (gas_limit / 2), 1 being at the gas target' CODEC(ZSTD(1)),
    `state_target_utilisation` Float64 COMMENT 'State gas / (gas_limit / 2), 1 being at the gas target' CODEC(ZSTD(1)),
    `state_bytes` UInt64 COMMENT 'New state bytes the block paid for: state gas / 1530, the EIP-8037 cost per state byte' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_block_gas_dimension_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 201600)
ORDER BY block_number
SETTINGS index_granularity = 8192
COMMENT 'Per-block EIP-8037 split of gas into the execution and the state dimension, from canonical_execution_transaction_gas'
