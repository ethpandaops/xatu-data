CREATE TABLE mainnet.int_verifier_precompile_call_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt64 COMMENT 'The block number' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'The transaction hash' CODEC(ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'The index of the transaction within the block' CODEC(DoubleDelta, ZSTD(1)),
    `call_frame_id` UInt32 COMMENT 'The frame that entered the verifier, as in int_transaction_call_frame. When the verifier calls itself again, the outermost of those frames' CODEC(ZSTD(1)),
    `verifier_address` String COMMENT 'The verifier: the execution context that called the precompiles, the first frame up the call tree not entered by DELEGATECALL or CALLCODE, so a proxy rather than its implementation. Lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `verifier_code_address` String COMMENT 'The contract whose code made the verifier\\'s first precompile call, usually the implementation behind a proxy. For an EIP-7702 account it is the account, not its delegate' CODEC(ZSTD(1)),
    `caller_address` String COMMENT 'The execution context that called the verifier, the first element of caller_addresses. Empty when the transaction called the verifier directly' CODEC(ZSTD(1)),
    `caller_addresses` Array(String) COMMENT 'Every execution context above the verifier, nearest first, ending at the transaction\\'s target, with consecutive repeats of one address merged. A rollup often reaches its verifier through a shared router or gateway, so find it with has(caller_addresses, rollup). The address that rollup called is arrayConcat([verifier_address], caller_addresses)[indexOf(caller_addresses, rollup)]' CODEC(ZSTD(1)),
    `precompile_addresses` Array(String) COMMENT 'The precompiles the verifier called itself, sorted, including others such as SHA-256 (0x02) and modexp (0x05). Calls made by contracts the verifier calls are not included' CODEC(ZSTD(1)),
    `precompile_call_counts` Array(UInt32) COMMENT 'Number of calls to each precompile in precompile_addresses, failed calls included' CODEC(ZSTD(1)),
    `precompile_gas` Array(UInt64) COMMENT 'Gas used by each precompile in precompile_addresses' CODEC(ZSTD(1)),
    `gas` UInt64 COMMENT 'Gas used by the call into the verifier, everything it called included, so calls into other verifiers, which have their own rows, count here too. For a verifier the transaction called directly, the transaction\\'s execution gas, without intrinsic gas or refund and with the code deposit of a creation. precompile_gas is the cost of verification' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_verifier_precompile_call_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 201600)
ORDER BY (block_number, transaction_hash, call_frame_id)
SETTINGS index_granularity = 8192
COMMENT 'Calls into verifiers, contracts that call BN254 (0x06-0x08), KZG point evaluation (0x0a) or EIP-2537 (0x0b-0x11) precompiles, one row per call with every precompile it used, its caller and the call path above it. A verifier called several times in a transaction has several rows. On mainnet from block 21,313,920 only: earlier blocks are missing, not zero'
