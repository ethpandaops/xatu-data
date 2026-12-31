CREATE TABLE holesky.int_execution_request_by_block
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt64 COMMENT 'The block number' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'The block timestamp' CODEC(DoubleDelta, ZSTD(1)),
    `withdrawal_request_count` UInt32 COMMENT 'Exit and partial withdrawal requests the EIP-7002 contract accepted in the block' CODEC(ZSTD(1)),
    `consolidation_request_count` UInt32 COMMENT 'Consolidation requests the EIP-7251 contract accepted in the block' CODEC(ZSTD(1))
)
ENGINE = Distributed('{cluster}', 'holesky', 'int_execution_request_by_block_local', cityHash64(block_number))
COMMENT 'Requests the withdrawal and consolidation request contracts accepted in each finalized block, with a row for every block'
