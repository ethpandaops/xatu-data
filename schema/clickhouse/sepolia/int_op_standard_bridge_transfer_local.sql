CREATE TABLE sepolia.int_op_standard_bridge_transfer_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `direction` LowCardinality(String) COMMENT 'deposit for L1 to L2, withdrawal for L2 to L1' CODEC(ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the event' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the event in the block' CODEC(ZSTD(1)),
    `bridge` String COMMENT 'L1StandardBridge proxy, lowercase 0x-prefixed. dim_bridge_contract names the chain of the bridges it lists' CODEC(ZSTD(1)),
    `token_address` Nullable(String) COMMENT 'L1 token, or null for ETH' CODEC(ZSTD(1)),
    `l2_token_address` Nullable(String) COMMENT 'L2 token, or null for ETH' CODEC(ZSTD(1)),
    `amount` UInt256 COMMENT 'Amount in the token base unit, or wei for ETH' CODEC(ZSTD(1)),
    `from_address` String COMMENT 'Sender: on L1 for deposits, on L2 for withdrawals' CODEC(ZSTD(1)),
    `to_address` String COMMENT 'Recipient: on L2 for deposits, on L1 for withdrawals' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_op_standard_bridge_transfer_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (block_number, transaction_hash, log_index)
SETTINGS index_granularity = 8192
COMMENT 'ETH and ERC-20 deposits and finalized withdrawals through every OP Stack L1StandardBridge on L1'
