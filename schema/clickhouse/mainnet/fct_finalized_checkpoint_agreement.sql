CREATE TABLE mainnet.fct_finalized_checkpoint_agreement
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(ZSTD(1)),
    `epoch` UInt32 COMMENT 'Finalized checkpoint epoch' CODEC(ZSTD(1)),
    `epoch_start_date_time` DateTime COMMENT 'Start of the finalized checkpoint epoch in UTC' CODEC(ZSTD(1)),
    `block_root` String COMMENT 'Finalized checkpoint block root reported by the most sentries, the greatest root on a tie' CODEC(ZSTD(1)),
    `node_count` UInt32 COMMENT 'Sentries whose beacon node reported any finalized checkpoint for the epoch' CODEC(ZSTD(1)),
    `block_root_node_count` UInt32 COMMENT 'Sentries whose beacon node reported block_root' CODEC(ZSTD(1)),
    `block_root_count` UInt32 COMMENT 'Distinct finalized checkpoint block roots reported for the epoch' CODEC(ZSTD(1)),
    `node_count_by_implementation` Map(String, UInt32) COMMENT 'Sentries that reported the epoch per consensus client implementation' CODEC(ZSTD(1)),
    `first_event_date_time` DateTime64(3) COMMENT 'When a sentry first received a finalized checkpoint event for the epoch' CODEC(ZSTD(1))
)
ENGINE = Distributed('{cluster}', 'mainnet', 'fct_finalized_checkpoint_agreement_local', cityHash64(epoch_start_date_time))
COMMENT 'How many sentry beacon nodes reported each epoch finalized and how many agree on its checkpoint root'
