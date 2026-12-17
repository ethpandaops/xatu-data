CREATE TABLE mainnet.int_arbitrum_delayed_message_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'Arbitrum chain of the bridge, such as arbitrum_one' CODEC(ZSTD(1)),
    `message_index` UInt64 COMMENT 'Position of the message in the bridge delayed inbox' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the MessageDelivered event' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that delivered the message' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the MessageDelivered event in the block' CODEC(ZSTD(1)),
    `bridge` String COMMENT 'Bridge that queued the message, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `inbox` String COMMENT 'Contract that delivered the message to the bridge, such as the Inbox or SequencerInbox' CODEC(ZSTD(1)),
    `inbox_registered` Bool COMMENT 'Whether dim_bridge_contract lists the inbox for this chain as an inbox or sequencer inbox' CODEC(ZSTD(1)),
    `kind` UInt8 COMMENT 'Arbitrum message type number' CODEC(ZSTD(1)),
    `kind_name` LowCardinality(String) COMMENT 'Message type: l2_message, l2_funded_by_l1, submit_retryable, eth_deposit, batch_posting_report, initialize, rollup_event or unknown' CODEC(ZSTD(1)),
    `sender` String COMMENT 'Sender as the bridge recorded it. The Inbox records the L1 caller aliased for L2' CODEC(ZSTD(1)),
    `l1_sender` String COMMENT 'L1 account that sent the message: sender unaliased for messages from a registered Inbox, otherwise sender as recorded' CODEC(ZSTD(1)),
    `message_data_hash` FixedString(66) COMMENT 'Hash of the message data the bridge committed to' CODEC(ZSTD(1)),
    `before_inbox_acc` FixedString(66) COMMENT 'Delayed inbox accumulator before this message' CODEC(ZSTD(1)),
    `base_fee_l1` UInt256 COMMENT 'L1 base fee in wei when the message was queued' CODEC(ZSTD(1)),
    `data_length` Nullable(UInt32) COMMENT 'Length of the message data in bytes, or null when no InboxMessageDelivered event carried it' CODEC(ZSTD(1)),
    `data_hash_matches` Nullable(Bool) COMMENT 'Whether the keccak256 of the logged message data equals message_data_hash, or null without logged data' CODEC(ZSTD(1)),
    `deposit_type` LowCardinality(String) COMMENT 'token (deposit through a registered gateway), eth (eth_deposit message), retryable (ETH sent with a retryable), l2_transaction (ETH sent with an L1-funded L2 transaction) or none. Token deposits move token_amount of token_address, the others eth_value' CODEC(ZSTD(1)),
    `eth_value` UInt256 COMMENT 'ETH in wei the message brought into the bridge: the eth_deposit amount, the whole retryable deposit including its L2 fees and any ETH a WETH gateway unwrapped, or the funded L2 transaction value' CODEC(ZSTD(1)),
    `l2_to` Nullable(String) COMMENT 'L2 recipient of an eth_deposit, retryable or funded L2 transaction, or null for other kinds' CODEC(ZSTD(1)),
    `l2_call_value` Nullable(UInt256) COMMENT 'ETH in wei a retryable passes to its L2 call' CODEC(ZSTD(1)),
    `max_submission_cost` Nullable(UInt256) COMMENT 'Most a retryable pays in wei to be submitted' CODEC(ZSTD(1)),
    `excess_fee_refund_address` Nullable(String) COMMENT 'L2 account a retryable refunds unused fees to' CODEC(ZSTD(1)),
    `call_value_refund_address` Nullable(String) COMMENT 'L2 account a retryable refunds its call value to if it is cancelled' CODEC(ZSTD(1)),
    `gas_limit` Nullable(UInt256) COMMENT 'L2 gas limit of a retryable' CODEC(ZSTD(1)),
    `max_fee_per_gas` Nullable(UInt256) COMMENT 'L2 max fee per gas in wei of a retryable' CODEC(ZSTD(1)),
    `gateway` Nullable(String) COMMENT 'Contract that sent the message and emitted a DepositInitiated event for it, or null. Any contract can, so check gateway_registered' CODEC(ZSTD(1)),
    `gateway_registered` Nullable(Bool) COMMENT 'Whether dim_bridge_contract lists the gateway as a token gateway for this chain, or null without a gateway' CODEC(ZSTD(1)),
    `token_address` Nullable(String) COMMENT 'L1 token the gateway reports depositing, or null without a gateway' CODEC(ZSTD(1)),
    `token_amount` Nullable(UInt256) COMMENT 'Amount the gateway reports depositing, in the token base unit, or null without a gateway' CODEC(ZSTD(1)),
    `token_from` Nullable(String) COMMENT 'L1 account the gateway reports taking the tokens from, or null without a gateway' CODEC(ZSTD(1)),
    `token_to` Nullable(String) COMMENT 'L2 account the gateway deposit credits, or null without a gateway' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_arbitrum_delayed_message_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (chain, message_index)
SETTINGS index_granularity = 8192
COMMENT 'Every message queued in the delayed inbox of an Arbitrum Nitro bridge, with its decoded data'
