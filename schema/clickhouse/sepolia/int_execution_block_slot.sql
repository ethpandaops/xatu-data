CREATE TABLE sepolia.int_execution_block_slot
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt64 COMMENT 'The block number' CODEC(DoubleDelta, ZSTD(1)),
    `block_hash` FixedString(66) COMMENT 'The execution block hash' CODEC(ZSTD(1)),
    `block_date_time` DateTime64(3) COMMENT 'The block timestamp' CODEC(DoubleDelta, ZSTD(1)),
    `slot` UInt64 COMMENT 'The beacon slot from the block header' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = Distributed('{cluster}', 'sepolia', 'int_execution_block_slot_local', cityHash64(slot))
COMMENT 'Execution block to beacon slot, from the EIP-7843 slot_number header field'
