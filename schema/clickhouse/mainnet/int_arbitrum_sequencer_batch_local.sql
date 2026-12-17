CREATE TABLE mainnet.int_arbitrum_sequencer_batch_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'Arbitrum chain of the sequencer inbox, such as arbitrum_one' CODEC(ZSTD(1)),
    `batch_sequence_number` UInt64 COMMENT 'Sequence number of the batch' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the SequencerBatchDelivered event' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that posted the batch' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the event in the block' CODEC(ZSTD(1)),
    `sequencer_inbox` String COMMENT 'SequencerInbox that accepted the batch, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `before_acc` FixedString(66) COMMENT 'Sequencer inbox accumulator before the batch' CODEC(ZSTD(1)),
    `after_acc` FixedString(66) COMMENT 'Sequencer inbox accumulator after the batch' CODEC(ZSTD(1)),
    `delayed_acc` FixedString(66) COMMENT 'Delayed inbox accumulator the batch read up to' CODEC(ZSTD(1)),
    `after_delayed_messages_read` UInt64 COMMENT 'Number of delayed messages the chain had read once this batch was included' CODEC(DoubleDelta, ZSTD(1)),
    `min_timestamp` UInt64 COMMENT 'Earliest L2 timestamp the batch may use, in unix seconds' CODEC(ZSTD(1)),
    `max_timestamp` UInt64 COMMENT 'Latest L2 timestamp the batch may use, in unix seconds' CODEC(ZSTD(1)),
    `min_block_number` UInt64 COMMENT 'Earliest L1 block number the batch may use' CODEC(ZSTD(1)),
    `max_block_number` UInt64 COMMENT 'Latest L1 block number the batch may use' CODEC(ZSTD(1)),
    `data_location` LowCardinality(String) COMMENT 'Where the batch data is: tx_input, separate_batch_event, no_data (forced inclusion), blob or unknown' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_arbitrum_sequencer_batch_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (chain, batch_sequence_number)
SETTINGS index_granularity = 8192
COMMENT 'Every batch an Arbitrum sequencer inbox accepted'
