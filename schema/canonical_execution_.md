
Data extracted from the execution layer. This data is only derived by a single instance, are deduped, and are more complete and reliable than the execution_layer_p2p tables. These tables can be reliably JOINed on to hydrate other tables with information

## Availability
- EthPandaOps Clickhouse
- Public Parquet Files

## Tables

<!-- schema_toc_start -->
- [`canonical_execution_block`](#canonical_execution_block)
- [`canonical_execution_transaction`](#canonical_execution_transaction)
- [`canonical_execution_traces`](#canonical_execution_traces)
- [`canonical_execution_logs`](#canonical_execution_logs)
- [`canonical_execution_contracts`](#canonical_execution_contracts)
- [`canonical_execution_four_byte_counts`](#canonical_execution_four_byte_counts)
- [`canonical_execution_address_appearances`](#canonical_execution_address_appearances)
- [`canonical_execution_balance_diffs`](#canonical_execution_balance_diffs)
- [`canonical_execution_balance_reads`](#canonical_execution_balance_reads)
- [`canonical_execution_erc20_transfers`](#canonical_execution_erc20_transfers)
- [`canonical_execution_erc721_transfers`](#canonical_execution_erc721_transfers)
- [`canonical_execution_native_transfers`](#canonical_execution_native_transfers)
- [`canonical_execution_nonce_diffs`](#canonical_execution_nonce_diffs)
- [`canonical_execution_nonce_reads`](#canonical_execution_nonce_reads)
- [`canonical_execution_storage_diffs`](#canonical_execution_storage_diffs)
- [`canonical_execution_storage_reads`](#canonical_execution_storage_reads)
- [`canonical_execution_transaction_structlog`](#canonical_execution_transaction_structlog)
- [`canonical_execution_transaction_structlog_agg`](#canonical_execution_transaction_structlog_agg)
<!-- schema_toc_end -->

<!-- schema_start -->
## canonical_execution_block

Contains canonical execution block data.

### Availability
Data is partitioned in chunks of **1000** on **block_number** for the following networks:

- **mainnet**: `0` to `26703000`
- **holesky**: `0` to `4710000`
- **sepolia**: `0` to `12406000`

### Examples

<details>
<summary>Parquet file</summary>

> https://data.ethpandaops.io/xatu/NETWORK/databases/default/canonical_execution_block/1000/CHUNK_NUMBER.parquet

To find the parquet file with the `block_number` you're looking for, you need the correct `CHUNK_NUMBER` which is in intervals of `1000`. Take the following examples;

Contains `block_number` between `0` and `999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_block/1000/0.parquet

Contains `block_number` between `50000` and `50999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_block/1000/50000.parquet

Contains `block_number` between `1000000` and `1001999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_block/1000/{1000..1001}000.parquet

```bash
docker run --rm -it clickhouse/clickhouse-server clickhouse local --query --query="""
    SELECT
        *
    FROM url('https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_block/1000/{50..51}000.parquet', 'Parquet')
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>Your Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
docker run --rm -it --net host clickhouse/clickhouse-server clickhouse client --query="""
    SELECT
        *
    FROM default.canonical_execution_block FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>EthPandaOps Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
echo """
    SELECT
        *
    FROM default.canonical_execution_block FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 3
    FORMAT Pretty
""" | curl "https://clickhouse-raw.xatu.ethpandaops.io" -u "$CLICKHOUSE_USER:$CLICKHOUSE_PASSWORD" --data-binary @-
```
</details>

### Columns
| Name | Type | Description |
|--------|------|-------------|
| **updated_date_time** | `DateTime` | *Timestamp when the record was last updated* |
| **block_date_time** | `DateTime64(3)` | *The block timestamp* |
| **block_number** | `UInt64` | *The block number* |
| **block_hash** | `FixedString(66)` | *The block hash* |
| **author** | `Nullable(String)` | *The block author* |
| **gas_used** | `Nullable(UInt64)` | *The block gas used, which after EIP-8037 is max(sum of execution gas, sum of state gas) over the transactions rather than the total of their gas_used. canonical_execution_transaction_gas holds the split* |
| **gas_limit** | `UInt64` | *The block gas limit* |
| **extra_data** | `Nullable(String)` | *The block extra data in hex* |
| **extra_data_string** | `Nullable(String)` | *The block extra data in UTF-8 string* |
| **base_fee_per_gas** | `Nullable(UInt64)` | *The block base fee per gas* |
| **meta_network_name** | `LowCardinality(String)` | *Ethereum network name* |
| **parent_hash** | `Nullable(FixedString(66))` | *The parent block hash* |
| **state_root** | `Nullable(FixedString(66))` | *The state root after executing the block* |
| **blob_gas_used** | `Nullable(UInt64)` | *The blob gas used by the block (EIP-4844). Null before Cancun* |
| **excess_blob_gas** | `Nullable(UInt64)` | *The excess blob gas of the block (EIP-4844). Null before Cancun* |
| **parent_beacon_block_root** | `Nullable(FixedString(66))` | *The beacon block root of the parent beacon block (EIP-4788). Null before Cancun, and on rows derived before this column existed* |
| **requests_hash** | `Nullable(FixedString(66))` | *The hash of the block\'s execution requests (EIP-7685). Null before Prague, and on rows derived before this column existed* |
| **block_access_list_hash** | `Nullable(FixedString(66))` | *The hash of the block\'s access list (EIP-7928). Null before Glamsterdam, and on rows derived before this column existed* |
| **slot_number** | `Nullable(UInt64)` | *The consensus slot the block was proposed for (EIP-7843). Null before Glamsterdam, and on rows derived before this column existed* |
| **transactions_root** | `Nullable(FixedString(66))` | *The root of the block\'s transaction trie. Null and on rows derived before this column existed* |
| **receipts_root** | `Nullable(FixedString(66))` | *The root of the block\'s receipt trie. Null and on rows derived before this column existed* |
| **logs_bloom** | `Nullable(String)` | *The bloom filter over the logs of the block, in hex. Null and on rows derived before this column existed* |
| **mix_hash** | `Nullable(FixedString(66))` | *The header\'s mixHash. After the merge it carries prevRandao, the beacon chain\'s randomness for the slot, and before it the proof-of-work mix hash. Null and on rows derived before this column existed* |
| **withdrawals_root** | `Nullable(FixedString(66))` | *The root of the block\'s withdrawal trie (EIP-4895). Null before Shanghai, and on rows derived before this column existed* |
| **size** | `Nullable(UInt64)` | *The size of the block in bytes, as the node reports it. Null and on rows derived before this column existed* |

## canonical_execution_transaction

Contains canonical execution transaction data.

### Availability
Data is partitioned in chunks of **1000** on **block_number** for the following networks:

- **mainnet**: `0` to `26703000`
- **holesky**: `0` to `4710000`
- **sepolia**: `0` to `12406000`

### Examples

<details>
<summary>Parquet file</summary>

> https://data.ethpandaops.io/xatu/NETWORK/databases/default/canonical_execution_transaction/1000/CHUNK_NUMBER.parquet

To find the parquet file with the `block_number` you're looking for, you need the correct `CHUNK_NUMBER` which is in intervals of `1000`. Take the following examples;

Contains `block_number` between `0` and `999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_transaction/1000/0.parquet

Contains `block_number` between `50000` and `50999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_transaction/1000/50000.parquet

Contains `block_number` between `1000000` and `1001999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_transaction/1000/{1000..1001}000.parquet

```bash
docker run --rm -it clickhouse/clickhouse-server clickhouse local --query --query="""
    SELECT
        *
    FROM url('https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_transaction/1000/{50..51}000.parquet', 'Parquet')
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>Your Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
docker run --rm -it --net host clickhouse/clickhouse-server clickhouse client --query="""
    SELECT
        *
    FROM default.canonical_execution_transaction FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>EthPandaOps Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
echo """
    SELECT
        *
    FROM default.canonical_execution_transaction FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 3
    FORMAT Pretty
""" | curl "https://clickhouse-raw.xatu.ethpandaops.io" -u "$CLICKHOUSE_USER:$CLICKHOUSE_PASSWORD" --data-binary @-
```
</details>

### Columns
| Name | Type | Description |
|--------|------|-------------|
| **updated_date_time** | `DateTime` | *Timestamp when the record was last updated* |
| **block_number** | `UInt64` | *The block number* |
| **transaction_index** | `UInt64` | *The transaction index* |
| **transaction_hash** | `FixedString(66)` | *The transaction hash* |
| **nonce** | `UInt64` | *The transaction nonce* |
| **from_address** | `String` | *The transaction from address* |
| **to_address** | `Nullable(String)` | *The transaction to address* |
| **value** | `UInt256` | *The transaction value in wei* |
| **input** | `Nullable(String)` | *The transaction input in hex* |
| **gas_limit** | `UInt64` | *The transaction gas limit* |
| **gas_used** | `UInt64` | *The transaction gas used, as the receipt charges it, which is not the sum of the EIP-8037 dimensions in canonical_execution_transaction_gas. The block\'s gas_used is the larger of the two sums over its transactions, so the block and its transactions no longer add up either* |
| **gas_price** | `UInt128` | *The transaction gas price* |
| **transaction_type** | `UInt8` | *The transaction type* |
| **max_priority_fee_per_gas** | `UInt64` | *The transaction max priority fee per gas* |
| **max_fee_per_gas** | `UInt64` | *The transaction max fee per gas* |
| **success** | `Bool` | *The transaction success* |
| **n_input_bytes** | `UInt32` | *The transaction input bytes* |
| **n_input_zero_bytes** | `UInt32` | *The transaction input zero bytes* |
| **n_input_nonzero_bytes** | `UInt32` | *The transaction input nonzero bytes* |
| **meta_network_name** | `LowCardinality(String)` | *Ethereum network name* |
| **max_priority_fee_per_gas_value** | `Nullable(UInt64)` | *The transaction max priority fee per gas. Null on a transaction type that signs a gas price instead, which is types 0 and 1. Supersedes max_priority_fee_per_gas, which cannot tell that from a tip of zero* |
| **max_fee_per_gas_value** | `Nullable(UInt64)` | *The transaction max fee per gas. Null on a transaction type that signs a gas price instead, which is types 0 and 1. Supersedes max_fee_per_gas, which cannot tell that from a cap of zero* |
| **max_fee_per_blob_gas** | `Nullable(UInt64)` | *The transaction max fee per blob gas (EIP-4844). Null on a transaction that carries no blobs* |
| **blob_versioned_hashes** | `Array(FixedString(66))` | *The versioned hash of each blob the transaction carries (EIP-4844)* |
| **authorization_chain_ids** | `Array(UInt256)` | *The chain ID of each EIP-7702 authorization in a set code transaction* |
| **authorization_addresses** | `Array(FixedString(42))` | *The address each EIP-7702 authorization delegates its authority\'s code to* |
| **authorization_nonces** | `Array(UInt64)` | *The authority nonce of each EIP-7702 authorization* |
| **authorization_authorities** | `Array(String)` | *The account that signed each EIP-7702 authorization, recovered from its signature. Empty when the signature does not recover, which the protocol ignores rather than rejecting the transaction for* |
| **n_access_list_addresses** | `Nullable(UInt32)` | *The number of addresses in the transaction\'s EIP-2930 access list. Null on a transaction type that signs no access list, which is type 0, and zero on a typed transaction that signs an empty one* |
| **access_list_addresses** | `Array(FixedString(42))` | *The addresses of the transaction\'s EIP-2930 access list, in order* |
| **access_list_storage_key_counts** | `Array(UInt32)` | *How many storage keys each address of the access list claims, in the same order as access_list_addresses* |
| **access_list_storage_keys** | `Array(FixedString(66))` | *The storage keys of the transaction\'s EIP-2930 access list, belonging to the addresses in order: the first access_list_storage_key_counts[1] of them to the first address, and so on* |

## canonical_execution_traces

Contains canonical execution traces data.

### Availability
Data is partitioned in chunks of **1000** on **block_number** for the following networks:

- **mainnet**: `0` to `26703000`
- **holesky**: `0` to `4710000`
- **sepolia**: `0` to `12406000`

### Examples

<details>
<summary>Parquet file</summary>

> https://data.ethpandaops.io/xatu/NETWORK/databases/default/canonical_execution_traces/1000/CHUNK_NUMBER.parquet

To find the parquet file with the `block_number` you're looking for, you need the correct `CHUNK_NUMBER` which is in intervals of `1000`. Take the following examples;

Contains `block_number` between `0` and `999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_traces/1000/0.parquet

Contains `block_number` between `50000` and `50999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_traces/1000/50000.parquet

Contains `block_number` between `1000000` and `1001999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_traces/1000/{1000..1001}000.parquet

```bash
docker run --rm -it clickhouse/clickhouse-server clickhouse local --query --query="""
    SELECT
        *
    FROM url('https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_traces/1000/{50..51}000.parquet', 'Parquet')
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>Your Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
docker run --rm -it --net host clickhouse/clickhouse-server clickhouse client --query="""
    SELECT
        *
    FROM default.canonical_execution_traces FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>EthPandaOps Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
echo """
    SELECT
        *
    FROM default.canonical_execution_traces FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 3
    FORMAT Pretty
""" | curl "https://clickhouse-raw.xatu.ethpandaops.io" -u "$CLICKHOUSE_USER:$CLICKHOUSE_PASSWORD" --data-binary @-
```
</details>

### Columns
| Name | Type | Description |
|--------|------|-------------|
| **updated_date_time** | `DateTime` | *Timestamp when the record was last updated* |
| **block_number** | `UInt64` | *The block number* |
| **transaction_index** | `UInt64` | *The transaction index* |
| **transaction_hash** | `FixedString(66)` | *The transaction hash* |
| **internal_index** | `UInt32` | *The internal index of the trace within the transaction* |
| **action_from** | `String` | *The from address of the action* |
| **action_to** | `Nullable(String)` | *The to address of the action* |
| **action_value** | `UInt256` | *The value of the action* |
| **action_gas** | `UInt64` | *The gas provided for the action* |
| **action_input** | `Nullable(String)` | *The input data for the action* |
| **action_call_type** | `LowCardinality(String)` | *The call type of the action* |
| **action_init** | `Nullable(String)` | *The initialization code for the action* |
| **action_reward_type** | `String` | *The reward type for the action* |
| **action_type** | `LowCardinality(String)` | *The type of the action* |
| **result_gas_used** | `UInt64` | *The gas used in the result* |
| **result_output** | `Nullable(String)` | *The output of the result* |
| **result_code** | `Nullable(String)` | *The code returned in the result* |
| **result_address** | `Nullable(String)` | *The address returned in the result* |
| **trace_address** | `Nullable(String)` | *The trace address* |
| **subtraces** | `UInt32` | *The number of subtraces* |
| **error** | `Nullable(String)` | *The error, if any, in the trace* |
| **meta_network_name** | `LowCardinality(String)` | *Ethereum network name* |

## canonical_execution_logs

Contains canonical execution logs data.

### Availability
Data is partitioned in chunks of **1000** on **block_number** for the following networks:

- **mainnet**: `0` to `26703000`
- **holesky**: `0` to `4710000`
- **sepolia**: `0` to `12406000`

### Examples

<details>
<summary>Parquet file</summary>

> https://data.ethpandaops.io/xatu/NETWORK/databases/default/canonical_execution_logs/1000/CHUNK_NUMBER.parquet

To find the parquet file with the `block_number` you're looking for, you need the correct `CHUNK_NUMBER` which is in intervals of `1000`. Take the following examples;

Contains `block_number` between `0` and `999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_logs/1000/0.parquet

Contains `block_number` between `50000` and `50999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_logs/1000/50000.parquet

Contains `block_number` between `1000000` and `1001999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_logs/1000/{1000..1001}000.parquet

```bash
docker run --rm -it clickhouse/clickhouse-server clickhouse local --query --query="""
    SELECT
        *
    FROM url('https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_logs/1000/{50..51}000.parquet', 'Parquet')
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>Your Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
docker run --rm -it --net host clickhouse/clickhouse-server clickhouse client --query="""
    SELECT
        *
    FROM default.canonical_execution_logs FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>EthPandaOps Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
echo """
    SELECT
        *
    FROM default.canonical_execution_logs FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 3
    FORMAT Pretty
""" | curl "https://clickhouse-raw.xatu.ethpandaops.io" -u "$CLICKHOUSE_USER:$CLICKHOUSE_PASSWORD" --data-binary @-
```
</details>

### Columns
| Name | Type | Description |
|--------|------|-------------|
| **updated_date_time** | `DateTime` | *Timestamp when the record was last updated* |
| **block_number** | `UInt64` | *The block number* |
| **transaction_index** | `UInt64` | *The transaction index* |
| **transaction_hash** | `FixedString(66)` | *The transaction hash associated with the log* |
| **internal_index** | `UInt32` | *The internal index of the log within the transaction* |
| **log_index** | `UInt32` | *The log index within the block* |
| **address** | `String` | *The address associated with the log* |
| **topic0** | `String` | *The first topic of the log* |
| **topic1** | `Nullable(String)` | *The second topic of the log* |
| **topic2** | `Nullable(String)` | *The third topic of the log* |
| **topic3** | `Nullable(String)` | *The fourth topic of the log* |
| **data** | `Nullable(String)` | *The data associated with the log* |
| **meta_network_name** | `LowCardinality(String)` | *Ethereum network name* |

## canonical_execution_contracts

Contains canonical execution contract data.

### Availability
Data is partitioned in chunks of **1000** on **block_number** for the following networks:

- **mainnet**: `0` to `26703000`
- **holesky**: `0` to `4710000`
- **sepolia**: `0` to `12406000`

### Examples

<details>
<summary>Parquet file</summary>

> https://data.ethpandaops.io/xatu/NETWORK/databases/default/canonical_execution_contracts/1000/CHUNK_NUMBER.parquet

To find the parquet file with the `block_number` you're looking for, you need the correct `CHUNK_NUMBER` which is in intervals of `1000`. Take the following examples;

Contains `block_number` between `0` and `999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_contracts/1000/0.parquet

Contains `block_number` between `50000` and `50999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_contracts/1000/50000.parquet

Contains `block_number` between `1000000` and `1001999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_contracts/1000/{1000..1001}000.parquet

```bash
docker run --rm -it clickhouse/clickhouse-server clickhouse local --query --query="""
    SELECT
        *
    FROM url('https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_contracts/1000/{50..51}000.parquet', 'Parquet')
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>Your Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
docker run --rm -it --net host clickhouse/clickhouse-server clickhouse client --query="""
    SELECT
        *
    FROM default.canonical_execution_contracts FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>EthPandaOps Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
echo """
    SELECT
        *
    FROM default.canonical_execution_contracts FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 3
    FORMAT Pretty
""" | curl "https://clickhouse-raw.xatu.ethpandaops.io" -u "$CLICKHOUSE_USER:$CLICKHOUSE_PASSWORD" --data-binary @-
```
</details>

### Columns
| Name | Type | Description |
|--------|------|-------------|
| **updated_date_time** | `DateTime` | *Timestamp when the record was last updated* |
| **block_number** | `UInt64` | *The block number* |
| **transaction_hash** | `FixedString(66)` | *The transaction hash that created the contract* |
| **internal_index** | `UInt32` | *The internal index of the contract creation within the transaction* |
| **create_index** | `UInt32` | *The create index* |
| **contract_address** | `String` | *The contract address* |
| **deployer** | `String` | *The address of the contract deployer* |
| **factory** | `String` | *The address of the factory that deployed the contract* |
| **init_code** | `String` | *The initialization code of the contract* |
| **code** | `Nullable(String)` | *The code of the contract* |
| **init_code_hash** | `String` | *The hash of the initialization code* |
| **n_init_code_bytes** | `UInt32` | *Number of bytes in the initialization code* |
| **n_code_bytes** | `UInt32` | *Number of bytes in the contract code* |
| **code_hash** | `String` | *The hash of the contract code* |
| **meta_network_name** | `LowCardinality(String)` | *Ethereum network name* |

## canonical_execution_four_byte_counts

Contains canonical execution four byte count data.


> Holesky is currently stuck at block `2402609`, waiting for reth release including the [fix](https://github.com/paradigmxyz/reth/issues/11272).

### Availability
Data is partitioned in chunks of **1000** on **block_number** for the following networks:

- **mainnet**: `0` to `26703000`
- **holesky**: `0` to `4710000`
- **sepolia**: `0` to `12406000`

### Examples

<details>
<summary>Parquet file</summary>

> https://data.ethpandaops.io/xatu/NETWORK/databases/default/canonical_execution_four_byte_counts/1000/CHUNK_NUMBER.parquet

To find the parquet file with the `block_number` you're looking for, you need the correct `CHUNK_NUMBER` which is in intervals of `1000`. Take the following examples;

Contains `block_number` between `0` and `999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_four_byte_counts/1000/0.parquet

Contains `block_number` between `50000` and `50999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_four_byte_counts/1000/50000.parquet

Contains `block_number` between `1000000` and `1001999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_four_byte_counts/1000/{1000..1001}000.parquet

```bash
docker run --rm -it clickhouse/clickhouse-server clickhouse local --query --query="""
    SELECT
        *
    FROM url('https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_four_byte_counts/1000/{50..51}000.parquet', 'Parquet')
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>Your Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
docker run --rm -it --net host clickhouse/clickhouse-server clickhouse client --query="""
    SELECT
        *
    FROM default.canonical_execution_four_byte_counts FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>EthPandaOps Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
echo """
    SELECT
        *
    FROM default.canonical_execution_four_byte_counts FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 3
    FORMAT Pretty
""" | curl "https://clickhouse-raw.xatu.ethpandaops.io" -u "$CLICKHOUSE_USER:$CLICKHOUSE_PASSWORD" --data-binary @-
```
</details>

### Columns
| Name | Type | Description |
|--------|------|-------------|
| **updated_date_time** | `DateTime` | *Timestamp when the record was last updated* |
| **block_number** | `UInt64` | *The block number* |
| **transaction_index** | `UInt64` | *The transaction index in the block* |
| **transaction_hash** | `FixedString(66)` | *The transaction hash* |
| **signature** | `String` | *The signature of the four byte count* |
| **size** | `UInt64` | *The size of the four byte count* |
| **count** | `UInt64` | *The count of the four byte count* |
| **meta_network_name** | `LowCardinality(String)` | *Ethereum network name* |

## canonical_execution_address_appearances

Contains canonical execution address appearance data.

### Availability
Data is partitioned in chunks of **1000** on **block_number** for the following networks:

- **mainnet**: `0` to `26703000`
- **holesky**: `0` to `4659000`
- **sepolia**: `0` to `12406000`

### Examples

<details>
<summary>Parquet file</summary>

> https://data.ethpandaops.io/xatu/NETWORK/databases/default/canonical_execution_address_appearances/1000/CHUNK_NUMBER.parquet

To find the parquet file with the `block_number` you're looking for, you need the correct `CHUNK_NUMBER` which is in intervals of `1000`. Take the following examples;

Contains `block_number` between `0` and `999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_address_appearances/1000/0.parquet

Contains `block_number` between `50000` and `50999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_address_appearances/1000/50000.parquet

Contains `block_number` between `1000000` and `1001999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_address_appearances/1000/{1000..1001}000.parquet

```bash
docker run --rm -it clickhouse/clickhouse-server clickhouse local --query --query="""
    SELECT
        *
    FROM url('https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_address_appearances/1000/{50..51}000.parquet', 'Parquet')
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>Your Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
docker run --rm -it --net host clickhouse/clickhouse-server clickhouse client --query="""
    SELECT
        *
    FROM default.canonical_execution_address_appearances FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>EthPandaOps Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
echo """
    SELECT
        *
    FROM default.canonical_execution_address_appearances FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 3
    FORMAT Pretty
""" | curl "https://clickhouse-raw.xatu.ethpandaops.io" -u "$CLICKHOUSE_USER:$CLICKHOUSE_PASSWORD" --data-binary @-
```
</details>

### Columns
| Name | Type | Description |
|--------|------|-------------|
| **updated_date_time** | `DateTime` | *Timestamp when the record was last updated* |
| **block_number** | `UInt64` | *The block number* |
| **transaction_hash** | `FixedString(66)` | *The transaction hash that caused the address appearance* |
| **internal_index** | `UInt32` | *The internal index of the address appearance within the transaction* |
| **address** | `String` | *The address of the address appearance* |
| **relationship** | `LowCardinality(String)` | *The relationship of the address to the transaction* |
| **meta_network_name** | `LowCardinality(String)` | *Ethereum network name* |

## canonical_execution_balance_diffs

Contains canonical execution balance diff data.

### Availability
Data is partitioned in chunks of **1000** on **block_number** for the following networks:

- **mainnet**: `0` to `26703000`
- **holesky**: `0` to `4710000`
- **sepolia**: `0` to `12406000`

### Examples

<details>
<summary>Parquet file</summary>

> https://data.ethpandaops.io/xatu/NETWORK/databases/default/canonical_execution_balance_diffs/1000/CHUNK_NUMBER.parquet

To find the parquet file with the `block_number` you're looking for, you need the correct `CHUNK_NUMBER` which is in intervals of `1000`. Take the following examples;

Contains `block_number` between `0` and `999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_balance_diffs/1000/0.parquet

Contains `block_number` between `50000` and `50999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_balance_diffs/1000/50000.parquet

Contains `block_number` between `1000000` and `1001999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_balance_diffs/1000/{1000..1001}000.parquet

```bash
docker run --rm -it clickhouse/clickhouse-server clickhouse local --query --query="""
    SELECT
        *
    FROM url('https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_balance_diffs/1000/{50..51}000.parquet', 'Parquet')
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>Your Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
docker run --rm -it --net host clickhouse/clickhouse-server clickhouse client --query="""
    SELECT
        *
    FROM default.canonical_execution_balance_diffs FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>EthPandaOps Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
echo """
    SELECT
        *
    FROM default.canonical_execution_balance_diffs FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 3
    FORMAT Pretty
""" | curl "https://clickhouse-raw.xatu.ethpandaops.io" -u "$CLICKHOUSE_USER:$CLICKHOUSE_PASSWORD" --data-binary @-
```
</details>

### Columns
| Name | Type | Description |
|--------|------|-------------|
| **updated_date_time** | `DateTime` | *Timestamp when the record was last updated* |
| **block_number** | `UInt64` | *The block number* |
| **transaction_index** | `UInt64` | *The transaction index in the block* |
| **transaction_hash** | `FixedString(66)` | *The transaction hash that caused the balance diff* |
| **internal_index** | `UInt32` | *The internal index of the balance diff within the transaction* |
| **address** | `String` | *The address of the balance diff* |
| **from_value** | `UInt256` | *The from value of the balance diff* |
| **to_value** | `UInt256` | *The to value of the balance diff* |
| **meta_network_name** | `LowCardinality(String)` | *Ethereum network name* |

## canonical_execution_balance_reads

Contains canonical execution balance read data.


> Holesky is currently stuck at block `2402609`, waiting for reth release including the [fix](https://github.com/paradigmxyz/reth/issues/11272).

### Availability
Data is partitioned in chunks of **1000** on **block_number** for the following networks:

- **mainnet**: `0` to `26703000`
- **holesky**: `0` to `4652000`
- **sepolia**: `0` to `12406000`

### Examples

<details>
<summary>Parquet file</summary>

> https://data.ethpandaops.io/xatu/NETWORK/databases/default/canonical_execution_balance_reads/1000/CHUNK_NUMBER.parquet

To find the parquet file with the `block_number` you're looking for, you need the correct `CHUNK_NUMBER` which is in intervals of `1000`. Take the following examples;

Contains `block_number` between `0` and `999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_balance_reads/1000/0.parquet

Contains `block_number` between `50000` and `50999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_balance_reads/1000/50000.parquet

Contains `block_number` between `1000000` and `1001999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_balance_reads/1000/{1000..1001}000.parquet

```bash
docker run --rm -it clickhouse/clickhouse-server clickhouse local --query --query="""
    SELECT
        *
    FROM url('https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_balance_reads/1000/{50..51}000.parquet', 'Parquet')
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>Your Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
docker run --rm -it --net host clickhouse/clickhouse-server clickhouse client --query="""
    SELECT
        *
    FROM default.canonical_execution_balance_reads FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>EthPandaOps Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
echo """
    SELECT
        *
    FROM default.canonical_execution_balance_reads FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 3
    FORMAT Pretty
""" | curl "https://clickhouse-raw.xatu.ethpandaops.io" -u "$CLICKHOUSE_USER:$CLICKHOUSE_PASSWORD" --data-binary @-
```
</details>

### Columns
| Name | Type | Description |
|--------|------|-------------|
| **updated_date_time** | `DateTime` | *Timestamp when the record was last updated* |
| **block_number** | `UInt64` | *The block number* |
| **transaction_index** | `UInt64` | *The transaction index in the block* |
| **transaction_hash** | `FixedString(66)` | *The transaction hash that caused the balance read* |
| **internal_index** | `UInt32` | *The internal index of the balance read within the transaction* |
| **address** | `String` | *The address of the balance read* |
| **balance** | `UInt256` | *The balance that was read* |
| **meta_network_name** | `LowCardinality(String)` | *Ethereum network name* |

## canonical_execution_erc20_transfers

Contains canonical execution ERC20 transfers data. Rows collected before this migration on a chain past Glamsterdam also hold EIP-7708 ETH transfer logs, which are not ERC-20 transfers and are no longer collected here

### Availability
Data is partitioned in chunks of **1000** on **block_number** for the following networks:

- **mainnet**: `0` to `26703000`
- **holesky**: `0` to `4710000`
- **sepolia**: `0` to `12406000`

### Examples

<details>
<summary>Parquet file</summary>

> https://data.ethpandaops.io/xatu/NETWORK/databases/default/canonical_execution_erc20_transfers/1000/CHUNK_NUMBER.parquet

To find the parquet file with the `block_number` you're looking for, you need the correct `CHUNK_NUMBER` which is in intervals of `1000`. Take the following examples;

Contains `block_number` between `0` and `999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_erc20_transfers/1000/0.parquet

Contains `block_number` between `50000` and `50999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_erc20_transfers/1000/50000.parquet

Contains `block_number` between `1000000` and `1001999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_erc20_transfers/1000/{1000..1001}000.parquet

```bash
docker run --rm -it clickhouse/clickhouse-server clickhouse local --query --query="""
    SELECT
        *
    FROM url('https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_erc20_transfers/1000/{50..51}000.parquet', 'Parquet')
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>Your Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
docker run --rm -it --net host clickhouse/clickhouse-server clickhouse client --query="""
    SELECT
        *
    FROM default.canonical_execution_erc20_transfers FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>EthPandaOps Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
echo """
    SELECT
        *
    FROM default.canonical_execution_erc20_transfers FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 3
    FORMAT Pretty
""" | curl "https://clickhouse-raw.xatu.ethpandaops.io" -u "$CLICKHOUSE_USER:$CLICKHOUSE_PASSWORD" --data-binary @-
```
</details>

### Columns
| Name | Type | Description |
|--------|------|-------------|
| **updated_date_time** | `DateTime` | *Timestamp when the record was last updated* |
| **block_number** | `UInt64` | *The block number* |
| **transaction_index** | `UInt64` | *The transaction index in the block* |
| **transaction_hash** | `FixedString(66)` | *The transaction hash* |
| **internal_index** | `UInt32` | *The internal index of the transfer within the transaction* |
| **log_index** | `UInt64` | *The log index in the block* |
| **erc20** | `String` | *The erc20 address* |
| **from_address** | `String` | *The from address* |
| **to_address** | `String` | *The to address* |
| **value** | `UInt256` | *The value of the transfer* |
| **meta_network_name** | `LowCardinality(String)` | *Ethereum network name* |

## canonical_execution_erc721_transfers

Contains canonical execution erc721 transfer data.

### Availability
Data is partitioned in chunks of **1000** on **block_number** for the following networks:

- **mainnet**: `0` to `26703000`
- **holesky**: `0` to `4710000`
- **sepolia**: `0` to `12406000`

### Examples

<details>
<summary>Parquet file</summary>

> https://data.ethpandaops.io/xatu/NETWORK/databases/default/canonical_execution_erc721_transfers/1000/CHUNK_NUMBER.parquet

To find the parquet file with the `block_number` you're looking for, you need the correct `CHUNK_NUMBER` which is in intervals of `1000`. Take the following examples;

Contains `block_number` between `0` and `999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_erc721_transfers/1000/0.parquet

Contains `block_number` between `50000` and `50999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_erc721_transfers/1000/50000.parquet

Contains `block_number` between `1000000` and `1001999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_erc721_transfers/1000/{1000..1001}000.parquet

```bash
docker run --rm -it clickhouse/clickhouse-server clickhouse local --query --query="""
    SELECT
        *
    FROM url('https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_erc721_transfers/1000/{50..51}000.parquet', 'Parquet')
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>Your Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
docker run --rm -it --net host clickhouse/clickhouse-server clickhouse client --query="""
    SELECT
        *
    FROM default.canonical_execution_erc721_transfers FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>EthPandaOps Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
echo """
    SELECT
        *
    FROM default.canonical_execution_erc721_transfers FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 3
    FORMAT Pretty
""" | curl "https://clickhouse-raw.xatu.ethpandaops.io" -u "$CLICKHOUSE_USER:$CLICKHOUSE_PASSWORD" --data-binary @-
```
</details>

### Columns
| Name | Type | Description |
|--------|------|-------------|
| **updated_date_time** | `DateTime` | *Timestamp when the record was last updated* |
| **block_number** | `UInt64` | *The block number* |
| **transaction_index** | `UInt64` | *The transaction index in the block* |
| **transaction_hash** | `FixedString(66)` | *The transaction hash* |
| **internal_index** | `UInt32` | *The internal index of the transfer within the transaction* |
| **log_index** | `UInt64` | *The log index in the block* |
| **erc721** | `String` | *The erc20 address* |
| **from_address** | `String` | *The from address* |
| **to_address** | `String` | *The to address* |
| **token** | `UInt256` | *The token id* |
| **meta_network_name** | `LowCardinality(String)` | *Ethereum network name* |

## canonical_execution_native_transfers

Contains canonical execution native transfer data.

### Availability
Data is partitioned in chunks of **1000** on **block_number** for the following networks:

- **mainnet**: `0` to `26703000`
- **holesky**: `0` to `4710000`
- **sepolia**: `0` to `12406000`

### Examples

<details>
<summary>Parquet file</summary>

> https://data.ethpandaops.io/xatu/NETWORK/databases/default/canonical_execution_native_transfers/1000/CHUNK_NUMBER.parquet

To find the parquet file with the `block_number` you're looking for, you need the correct `CHUNK_NUMBER` which is in intervals of `1000`. Take the following examples;

Contains `block_number` between `0` and `999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_native_transfers/1000/0.parquet

Contains `block_number` between `50000` and `50999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_native_transfers/1000/50000.parquet

Contains `block_number` between `1000000` and `1001999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_native_transfers/1000/{1000..1001}000.parquet

```bash
docker run --rm -it clickhouse/clickhouse-server clickhouse local --query --query="""
    SELECT
        *
    FROM url('https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_native_transfers/1000/{50..51}000.parquet', 'Parquet')
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>Your Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
docker run --rm -it --net host clickhouse/clickhouse-server clickhouse client --query="""
    SELECT
        *
    FROM default.canonical_execution_native_transfers FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>EthPandaOps Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
echo """
    SELECT
        *
    FROM default.canonical_execution_native_transfers FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 3
    FORMAT Pretty
""" | curl "https://clickhouse-raw.xatu.ethpandaops.io" -u "$CLICKHOUSE_USER:$CLICKHOUSE_PASSWORD" --data-binary @-
```
</details>

### Columns
| Name | Type | Description |
|--------|------|-------------|
| **updated_date_time** | `DateTime` | *Timestamp when the record was last updated* |
| **block_number** | `UInt64` | *The block number* |
| **transaction_index** | `UInt64` | *The transaction index in the block* |
| **transaction_hash** | `FixedString(66)` | *The transaction hash* |
| **internal_index** | `UInt32` | *The internal index of the transfer within the transaction* |
| **transfer_index** | `UInt64` | *The transfer index* |
| **from_address** | `String` | *The from address* |
| **to_address** | `String` | *The to address* |
| **value** | `UInt256` | *The value of the approval* |
| **meta_network_name** | `LowCardinality(String)` | *Ethereum network name* |

## canonical_execution_nonce_diffs

Contains canonical execution nonce diff data.

### Availability
Data is partitioned in chunks of **1000** on **block_number** for the following networks:

- **mainnet**: `0` to `26703000`
- **holesky**: `0` to `4710000`
- **sepolia**: `0` to `12406000`

### Examples

<details>
<summary>Parquet file</summary>

> https://data.ethpandaops.io/xatu/NETWORK/databases/default/canonical_execution_nonce_diffs/1000/CHUNK_NUMBER.parquet

To find the parquet file with the `block_number` you're looking for, you need the correct `CHUNK_NUMBER` which is in intervals of `1000`. Take the following examples;

Contains `block_number` between `0` and `999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_nonce_diffs/1000/0.parquet

Contains `block_number` between `50000` and `50999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_nonce_diffs/1000/50000.parquet

Contains `block_number` between `1000000` and `1001999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_nonce_diffs/1000/{1000..1001}000.parquet

```bash
docker run --rm -it clickhouse/clickhouse-server clickhouse local --query --query="""
    SELECT
        *
    FROM url('https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_nonce_diffs/1000/{50..51}000.parquet', 'Parquet')
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>Your Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
docker run --rm -it --net host clickhouse/clickhouse-server clickhouse client --query="""
    SELECT
        *
    FROM default.canonical_execution_nonce_diffs FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>EthPandaOps Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
echo """
    SELECT
        *
    FROM default.canonical_execution_nonce_diffs FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 3
    FORMAT Pretty
""" | curl "https://clickhouse-raw.xatu.ethpandaops.io" -u "$CLICKHOUSE_USER:$CLICKHOUSE_PASSWORD" --data-binary @-
```
</details>

### Columns
| Name | Type | Description |
|--------|------|-------------|
| **updated_date_time** | `DateTime` | *Timestamp when the record was last updated* |
| **block_number** | `UInt64` | *The block number* |
| **transaction_index** | `UInt64` | *The transaction index in the block* |
| **transaction_hash** | `FixedString(66)` | *The transaction hash that caused the nonce diff* |
| **internal_index** | `UInt32` | *The internal index of the nonce diff within the transaction* |
| **address** | `String` | *The address of the nonce diff* |
| **from_value** | `UInt64` | *The from value of the nonce diff* |
| **to_value** | `UInt64` | *The to value of the nonce diff* |
| **meta_network_name** | `LowCardinality(String)` | *Ethereum network name* |

## canonical_execution_nonce_reads

Contains canonical execution nonce read data.


> Holesky is currently stuck at block `2402609`, waiting for reth release including the [fix](https://github.com/paradigmxyz/reth/issues/11272).

### Availability
Data is partitioned in chunks of **1000** on **block_number** for the following networks:

- **mainnet**: `0` to `26703000`
- **holesky**: `0` to `4657000`
- **sepolia**: `0` to `12406000`

### Examples

<details>
<summary>Parquet file</summary>

> https://data.ethpandaops.io/xatu/NETWORK/databases/default/canonical_execution_nonce_reads/1000/CHUNK_NUMBER.parquet

To find the parquet file with the `block_number` you're looking for, you need the correct `CHUNK_NUMBER` which is in intervals of `1000`. Take the following examples;

Contains `block_number` between `0` and `999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_nonce_reads/1000/0.parquet

Contains `block_number` between `50000` and `50999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_nonce_reads/1000/50000.parquet

Contains `block_number` between `1000000` and `1001999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_nonce_reads/1000/{1000..1001}000.parquet

```bash
docker run --rm -it clickhouse/clickhouse-server clickhouse local --query --query="""
    SELECT
        *
    FROM url('https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_nonce_reads/1000/{50..51}000.parquet', 'Parquet')
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>Your Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
docker run --rm -it --net host clickhouse/clickhouse-server clickhouse client --query="""
    SELECT
        *
    FROM default.canonical_execution_nonce_reads FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>EthPandaOps Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
echo """
    SELECT
        *
    FROM default.canonical_execution_nonce_reads FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 3
    FORMAT Pretty
""" | curl "https://clickhouse-raw.xatu.ethpandaops.io" -u "$CLICKHOUSE_USER:$CLICKHOUSE_PASSWORD" --data-binary @-
```
</details>

### Columns
| Name | Type | Description |
|--------|------|-------------|
| **updated_date_time** | `DateTime` | *Timestamp when the record was last updated* |
| **block_number** | `UInt64` | *The block number* |
| **transaction_index** | `UInt64` | *The transaction index in the block* |
| **transaction_hash** | `FixedString(66)` | *The transaction hash that caused the nonce read* |
| **internal_index** | `UInt32` | *The internal index of the nonce read within the transaction* |
| **address** | `String` | *The address of the nonce read* |
| **nonce** | `UInt64` | *The nonce that was read* |
| **meta_network_name** | `LowCardinality(String)` | *Ethereum network name* |

## canonical_execution_storage_diffs

Contains canonical execution storage diffs data.

### Availability
Data is partitioned in chunks of **1000** on **block_number** for the following networks:

- **mainnet**: `0` to `26703000`
- **holesky**: `0` to `4710000`
- **sepolia**: `0` to `12406000`

### Examples

<details>
<summary>Parquet file</summary>

> https://data.ethpandaops.io/xatu/NETWORK/databases/default/canonical_execution_storage_diffs/1000/CHUNK_NUMBER.parquet

To find the parquet file with the `block_number` you're looking for, you need the correct `CHUNK_NUMBER` which is in intervals of `1000`. Take the following examples;

Contains `block_number` between `0` and `999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_storage_diffs/1000/0.parquet

Contains `block_number` between `50000` and `50999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_storage_diffs/1000/50000.parquet

Contains `block_number` between `1000000` and `1001999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_storage_diffs/1000/{1000..1001}000.parquet

```bash
docker run --rm -it clickhouse/clickhouse-server clickhouse local --query --query="""
    SELECT
        *
    FROM url('https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_storage_diffs/1000/{50..51}000.parquet', 'Parquet')
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>Your Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
docker run --rm -it --net host clickhouse/clickhouse-server clickhouse client --query="""
    SELECT
        *
    FROM default.canonical_execution_storage_diffs FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>EthPandaOps Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
echo """
    SELECT
        *
    FROM default.canonical_execution_storage_diffs FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 3
    FORMAT Pretty
""" | curl "https://clickhouse-raw.xatu.ethpandaops.io" -u "$CLICKHOUSE_USER:$CLICKHOUSE_PASSWORD" --data-binary @-
```
</details>

### Columns
| Name | Type | Description |
|--------|------|-------------|
| **updated_date_time** | `DateTime` | *Timestamp when the record was last updated* |
| **block_number** | `UInt64` | *The block number* |
| **transaction_index** | `UInt64` | *The transaction index* |
| **transaction_hash** | `FixedString(66)` | *The transaction hash associated with the storage diff* |
| **internal_index** | `UInt32` | *The internal index of the storage diff within the transaction* |
| **address** | `String` | *The address associated with the storage diff* |
| **slot** | `String` | *The storage slot key* |
| **from_value** | `String` | *The original value before the storage diff* |
| **to_value** | `String` | *The new value after the storage diff* |
| **meta_network_name** | `LowCardinality(String)` | *Ethereum network name* |

## canonical_execution_storage_reads

Contains canonical execution storage reads data.


> Mainnet is currently back-filling and not yet available publicly. Holesky is currently stuck at block `2402609`, waiting for reth release including the [fix](https://github.com/paradigmxyz/reth/issues/11272).

### Availability
Data is partitioned in chunks of **1000** on **block_number** for the following networks:

- **holesky**: `0` to `4652000`
- **sepolia**: `0` to `12406000`

### Examples

<details>
<summary>Parquet file</summary>

> https://data.ethpandaops.io/xatu/NETWORK/databases/default/canonical_execution_storage_reads/1000/CHUNK_NUMBER.parquet

To find the parquet file with the `block_number` you're looking for, you need the correct `CHUNK_NUMBER` which is in intervals of `1000`. Take the following examples;

Contains `block_number` between `0` and `999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_storage_reads/1000/0.parquet

Contains `block_number` between `50000` and `50999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_storage_reads/1000/50000.parquet

Contains `block_number` between `1000000` and `1001999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_storage_reads/1000/{1000..1001}000.parquet

```bash
docker run --rm -it clickhouse/clickhouse-server clickhouse local --query --query="""
    SELECT
        *
    FROM url('https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_storage_reads/1000/{50..51}000.parquet', 'Parquet')
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>Your Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
docker run --rm -it --net host clickhouse/clickhouse-server clickhouse client --query="""
    SELECT
        *
    FROM default.canonical_execution_storage_reads FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>EthPandaOps Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
echo """
    SELECT
        *
    FROM default.canonical_execution_storage_reads FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 3
    FORMAT Pretty
""" | curl "https://clickhouse-raw.xatu.ethpandaops.io" -u "$CLICKHOUSE_USER:$CLICKHOUSE_PASSWORD" --data-binary @-
```
</details>

### Columns
| Name | Type | Description |
|--------|------|-------------|
| **updated_date_time** | `DateTime` | *Timestamp when the record was last updated* |
| **block_number** | `UInt64` | *The block number* |
| **transaction_index** | `UInt64` | *The transaction index* |
| **transaction_hash** | `FixedString(66)` | *The transaction hash associated with the storage read* |
| **internal_index** | `UInt32` | *The internal index of the storage read within the transaction* |
| **contract_address** | `String` | *The contract address associated with the storage read* |
| **slot** | `String` | *The storage slot key* |
| **value** | `String` | *The value read from the storage slot* |
| **meta_network_name** | `LowCardinality(String)` | *Ethereum network name* |

## canonical_execution_transaction_structlog

Contains canonical execution transaction structlog data.


> From execution-processor [v0.3.0](https://github.com/ethpandaops/execution-processor/releases/tag/v0.3.0) (2026-10-20), `return_data` is set only on the first opcode after a `CALL`, `CALLCODE`, `DELEGATECALL`, `STATICCALL`, `CREATE` or `CREATE2` returns, and holds the buffer that call left (`NULL` if empty). Earlier rows carried the buffer on every opcode. To get the buffer at any opcode, take the `return_data` of the latest row in the same `call_frame_id` whose previous row in that frame is a call or create (empty if none).

### Availability
Data is partitioned in chunks of **100** on **block_number** for the following networks:

- **mainnet**: `22731300` to `24294300`

### Examples

<details>
<summary>Parquet file</summary>

> https://data.ethpandaops.io/xatu/NETWORK/databases/default/canonical_execution_transaction_structlog/100/CHUNK_NUMBER.parquet

To find the parquet file with the `block_number` you're looking for, you need the correct `CHUNK_NUMBER` which is in intervals of `100`. Take the following examples;

Contains `block_number` between `0` and `99`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_transaction_structlog/100/0.parquet

Contains `block_number` between `22731300` and `22731399`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_transaction_structlog/100/22731300.parquet

Contains `block_number` between `100000` and `100199`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_transaction_structlog/100/{1000..1001}00.parquet

```bash
docker run --rm -it clickhouse/clickhouse-server clickhouse local --query --query="""
    SELECT
        *
    FROM url('https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_transaction_structlog/100/{227313..227314}00.parquet', 'Parquet')
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>Your Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
docker run --rm -it --net host clickhouse/clickhouse-server clickhouse client --query="""
    SELECT
        *
    FROM default.canonical_execution_transaction_structlog FINAL
    WHERE
        block_number BETWEEN 5000 AND 5100
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>EthPandaOps Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
echo """
    SELECT
        *
    FROM default.canonical_execution_transaction_structlog FINAL
    WHERE
        block_number BETWEEN 5000 AND 5100
    LIMIT 3
    FORMAT Pretty
""" | curl "https://clickhouse-raw.xatu.ethpandaops.io" -u "$CLICKHOUSE_USER:$CLICKHOUSE_PASSWORD" --data-binary @-
```
</details>

### Columns
| Name | Type | Description |
|--------|------|-------------|
| **updated_date_time** | `DateTime` | *Timestamp when the record was last updated* |
| **block_number** | `UInt64` | *The block number* |
| **transaction_hash** | `FixedString(66)` | *The transaction hash* |
| **transaction_index** | `UInt64` | *The transaction position in the block* |
| **transaction_gas** | `UInt64` | *The transaction gas* |
| **transaction_failed** | `Bool` | *The transaction failed* |
| **transaction_return_value** | `Nullable(String)` | *The transaction return value* |
| **index** | `UInt32` | *The index of this structlog in this transaction* |
| **operation** | `LowCardinality(String)` | *The operation* |
| **gas** | `UInt64` | *The gas* |
| **gas_cost** | `UInt64` | *The gas cost* |
| **gas_used** | `UInt64` | *Actual gas consumed (computed from consecutive gas values)* |
| **gas_self** | `UInt64` | *Gas consumed by this opcode only, excludes child frame gas for CALL/CREATE opcodes. sum(gas_self) = total execution gas without double counting* |
| **depth** | `UInt64` | *The depth* |
| **return_data** | `Nullable(String)` | *Return data buffer left by the CALL/CREATE-family opcode that just returned in this frame, set only on the first opcode after that call returns (NULL if empty). The buffer at any other opcode is the return_data of the latest such row in the same call_frame_id. Before execution-processor v0.3.0 (2026-10-20) the buffer was repeated on every opcode* |
| **refund** | `Nullable(UInt64)` | *The refund* |
| **error** | `Nullable(String)` | *The error* |
| **call_to_address** | `Nullable(String)` | *Target address of a CALL, CALLCODE, DELEGATECALL or STATICCALL, or the address a CREATE or CREATE2 deployed (zero address if it failed). Before execution-processor v0.4.0 (2026-10-20) CREATE and CREATE2 rows from embedded (erigone) tracing had NULL* |
| **call_frame_id** | `UInt32` | *Sequential identifier for the call frame within the transaction* |
| **call_frame_path** | `Array(UInt32)` | *Path of frame IDs from root to current frame* |
| **meta_network_name** | `LowCardinality(String)` | *Ethereum network name* |
| **synthetic** | `Bool` | *True for the row added after a CALL-family opcode whose target ran no code (an EOA or empty account, not a precompile). It has the CALL\'s index, depth + 1, its own call_frame_id and an empty operation. Before execution-processor v0.4.0 (2026-10-20) these rows shared the CALL row\'s key and one of the two was lost on merge* |

## canonical_execution_transaction_structlog_agg

Aggregated EVM execution data. Summary rows (operation="") contain frame metadata. Per-opcode rows contain aggregated gas/count per (frame, opcode).

### Availability
Data is partitioned in chunks of **100** on **block_number** for the following networks:

- **mainnet**: `` to ``

### Examples

<details>
<summary>Parquet file</summary>

> https://data.ethpandaops.io/xatu/NETWORK/databases/default/canonical_execution_transaction_structlog_agg/100/CHUNK_NUMBER.parquet

To find the parquet file with the `block_number` you're looking for, you need the correct `CHUNK_NUMBER` which is in intervals of `100`. Take the following examples;

Contains `block_number` between `0` and `99`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_transaction_structlog_agg/100/0.parquet

Contains `block_number` between `5000` and `5099`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_transaction_structlog_agg/100/5000.parquet

Contains `block_number` between `100000` and `100199`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_transaction_structlog_agg/100/{1000..1001}00.parquet

```bash
docker run --rm -it clickhouse/clickhouse-server clickhouse local --query --query="""
    SELECT
        *
    FROM url('https://data.ethpandaops.io/xatu/mainnet/databases/default/canonical_execution_transaction_structlog_agg/100/{50..51}00.parquet', 'Parquet')
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>Your Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
docker run --rm -it --net host clickhouse/clickhouse-server clickhouse client --query="""
    SELECT
        *
    FROM default.canonical_execution_transaction_structlog_agg FINAL
    WHERE
        block_number BETWEEN 5000 AND 5100
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>EthPandaOps Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
echo """
    SELECT
        *
    FROM default.canonical_execution_transaction_structlog_agg FINAL
    WHERE
        block_number BETWEEN 5000 AND 5100
    LIMIT 3
    FORMAT Pretty
""" | curl "https://clickhouse-raw.xatu.ethpandaops.io" -u "$CLICKHOUSE_USER:$CLICKHOUSE_PASSWORD" --data-binary @-
```
</details>

### Columns
| Name | Type | Description |
|--------|------|-------------|
| **updated_date_time** | `DateTime` | *Timestamp when the record was last updated* |
| **block_number** | `UInt64` | *The block number* |
| **transaction_hash** | `FixedString(66)` | *The transaction hash* |
| **transaction_index** | `UInt64` | *The transaction position in the block* |
| **call_frame_id** | `UInt32` | *Sequential frame ID within the transaction (0=root)* |
| **parent_call_frame_id** | `Nullable(UInt32)` | *Parent frame ID (NULL for root frame)* |
| **call_frame_path** | `Array(UInt32)` | *Path of frame IDs from root to current frame* |
| **depth** | `UInt32` | *Call nesting depth (0=root)* |
| **target_address** | `Nullable(String)` | *Contract address being called* |
| **call_type** | `LowCardinality(String)` | *Call type: CALL/DELEGATECALL/STATICCALL/CALLCODE/CREATE/CREATE2 (empty for root)* |
| **operation** | `LowCardinality(String)` | *Opcode name for per-opcode rows, empty string for frame summary rows* |
| **opcode_count** | `UInt64` | *Number of opcodes (total for summary row, count for per-opcode row)* |
| **error_count** | `UInt64` | *Number of errors* |
| **gas** | `UInt64` | *Gas consumed: SUM(gas_self) for per-opcode, frame self gas for summary* |
| **gas_cumulative** | `UInt64` | *Cumulative gas: SUM(gas_used) for per-opcode, frame total for summary* |
| **min_depth** | `UInt32` | *Minimum depth where opcode appeared (per-opcode rows)* |
| **max_depth** | `UInt32` | *Maximum depth where opcode appeared (per-opcode rows)* |
| **memory_words_sum_before** | `UInt64` | *SUM(ceil(memory_bytes/32)) before each opcode executes. Used with sq_sum to compute memory expansion gas.* |
| **memory_words_sum_after** | `UInt64` | *SUM(ceil(memory_bytes/32)) after each opcode executes.* |
| **memory_words_sq_sum_before** | `UInt64` | *SUM(words_before²). With sum_before, enables exact memory gas via E[cost(after)] - E[cost(before)].* |
| **memory_words_sq_sum_after** | `UInt64` | *SUM(words_after²). With sum_after, enables exact memory gas via E[cost(after)] - E[cost(before)].* |
| **memory_expansion_gas** | `UInt64` | *SUM(memory_expansion_gas). Exact per-opcode memory expansion cost, pre-computed to avoid intDiv rounding in SQL reconstruction.* |
| **cold_access_count** | `UInt64` | *Number of cold storage/account accesses (EIP-2929). cold_gas = cold_count * (cold_cost - warm_cost).* |
| **gas_refund** | `Nullable(UInt64)` | *Gas refund (root summary row only)* |
| **intrinsic_gas** | `Nullable(UInt64)` | *Intrinsic gas (root summary row only, computed)* |
| **meta_network_name** | `LowCardinality(String)` | *Ethereum network name* |
| **precompile_success** | `Nullable(Bool)` | *The precompile\'s own outcome: false when it failed (malformed input, out of gas) or the call failed before it ran (call depth, insufficient balance). A caller that later reverts does not change it. Not whether a check passed: ecrecover (0x01) and P256VERIFY (0x100) succeed with empty output on an invalid signature, the bn254 (0x08) and BLS12-381 (0x0f) pairings succeed with a zero word when the check fails, and KZG point evaluation (0x0a) fails on an invalid proof. Set on the summary row of a precompile frame, or the root row of a transaction sent straight to a precompile, when the trace reported the call. NULL elsewhere, on rows written by an execution-processor before v0.7.1 (erigone before v0.1.3, including rows written after this column was added), and on frames of RPC traces without stacks. A processor tracing over RPC decides precompiles by address, so it also sets it for a call to a precompile address before its fork, and sets it on the root row of a transaction sent to a precompile address from the transaction\'s outcome* |
| **precompile_input_size** | `Nullable(UInt32)` | *Length of the input of the call into the precompile, in bytes. Set and NULL exactly as precompile_success* |
| **precompile_input** | `Nullable(String)` | *The bytes a call into modexp (0x05) reads, as 0x-prefixed hex: its input cut after the 96 bytes of base, exponent and modulus lengths and the base, exponent and modulus they declare, each counted as at most 1024 bytes (3168 bytes at most). An input shorter than that is stored whole and unpadded, so pad it with zeros past its end, including inside the 96-byte header, before reading the modulus. An empty input is stored as 0x. A length above 1024 fails from Osaka (EIP-7823), and before Osaka such a call keeps only part of what follows. NULL for other precompiles, on rows that are not a precompile call, on rows written by an execution-processor before v0.7.1 (erigone before v0.1.3) and on rows from a processor tracing over RPC* |
| **state_gas** | `Nullable(UInt64)` | *The state gas (EIP-8037) in gas, so execution gas is gas less state_gas. The root summary row\'s gas, gas_cumulative and state_gas also include what a transaction pays outside its opcodes from Glamsterdam: its EIP-7702 authorizations, the account it creates, loading a delegated recipient\'s code, its code deposit, and a precompile it calls directly. NULL before Glamsterdam, on rows written by an execution-processor before v0.7.6, and on rows from a processor tracing over RPC* |

<!-- schema_end -->
