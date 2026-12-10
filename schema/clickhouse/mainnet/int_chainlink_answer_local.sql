CREATE TABLE mainnet.int_chainlink_answer_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `aggregator` String COMMENT 'Aggregator that published the answer, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the AnswerUpdated event' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the event in the block' CODEC(ZSTD(1)),
    `round_id` UInt64 COMMENT 'Aggregator round of the answer' CODEC(ZSTD(1)),
    `answer` Int256 COMMENT 'Answer as published, scaled by the feed decimals' CODEC(ZSTD(1)),
    `updated_at` DateTime COMMENT 'Time the aggregator reports for the answer' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_chainlink_answer_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (aggregator, block_number, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Every answer a Chainlink aggregator published, from its AnswerUpdated events'
