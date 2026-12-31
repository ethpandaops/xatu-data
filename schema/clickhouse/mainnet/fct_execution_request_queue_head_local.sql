CREATE TABLE mainnet.fct_execution_request_queue_head_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `contract` LowCardinality(String) COMMENT 'withdrawal for the EIP-7002 contract, which takes exits and partial withdrawals, or consolidation for the EIP-7251 one' CODEC(ZSTD(1)),
    `block_number` UInt64 COMMENT 'The newest block counted. The other columns are the contract\\'s state after it' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the newest block counted' CODEC(DoubleDelta, ZSTD(1)),
    `excess` UInt64 COMMENT 'The contract\\'s excess, which sets the fee in wei for each request in the next block: fake_exponential(1, excess, 17)' CODEC(ZSTD(1)),
    `queue_length` UInt64 COMMENT 'Requests in the contract the beacon chain has not taken yet' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_execution_request_queue_head_local', '{replica}', updated_date_time)
ORDER BY contract
SETTINGS index_granularity = 8192
COMMENT 'What the withdrawal and consolidation request contracts hold after the newest block seen at head, one row per contract'
