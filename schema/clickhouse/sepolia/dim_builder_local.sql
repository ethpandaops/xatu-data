CREATE TABLE sepolia.dim_builder_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `builder_index` UInt64 COMMENT 'The index of the builder in the registry' CODEC(ZSTD(1)),
    `pubkey` String COMMENT 'The public key of the builder' CODEC(ZSTD(1)),
    `execution_address` String COMMENT 'The execution address of the builder, which identifies its operator' CODEC(ZSTD(1)),
    `deposit_epoch` UInt64 COMMENT 'The epoch in which the builder was added to the registry, so blocks from an earlier epoch at this index belong to a previous builder' CODEC(ZSTD(1)),
    `label` String COMMENT 'The latest extra_data of a canonical block the builder won, with any trailing commit hash removed, empty if none was set' CODEC(ZSTD(1)),
    `operator` String COMMENT 'The operator name: the label of the lowest builder index with a label among builders sharing the execution address, else the execution address' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/dim_builder_local', '{replica}', updated_date_time)
ORDER BY (builder_index, pubkey)
SETTINGS index_granularity = 8192
COMMENT 'Gloas (ePBS): builders with the operator they belong to, grouped by execution address and named by the extra_data of the blocks they won'
