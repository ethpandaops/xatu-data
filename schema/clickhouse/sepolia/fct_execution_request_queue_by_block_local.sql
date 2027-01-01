CREATE TABLE sepolia.fct_execution_request_queue_by_block_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `contract` LowCardinality(String) COMMENT 'withdrawal for the EIP-7002 contract, which takes exits and partial withdrawals, or consolidation for the EIP-7251 one' CODEC(ZSTD(1)),
    `block_number` UInt64 COMMENT 'The block number' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'The block timestamp' CODEC(DoubleDelta, ZSTD(1)),
    `request_count` UInt32 COMMENT 'Requests the contract accepted in the block' CODEC(ZSTD(1)),
    `excess` UInt64 COMMENT 'The contract\\'s excess after the block, which sets the fee in wei for each request in the next one: fake_exponential(1, excess, 17)' CODEC(ZSTD(1)),
    `queue_length` UInt64 COMMENT 'Requests in the contract the beacon chain had not taken after the block' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_execution_request_queue_by_block_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (contract, block_number)
SETTINGS index_granularity = 8192
COMMENT 'What the withdrawal and consolidation request contracts held after each block, up to the newest one seen at head'
