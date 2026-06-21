# Source Performance Analysis Report

_Generated: 2026-06-21T04:56:15.903507 UTC_

## Executive Summary

| Severity | Count |
|----------|-------|
| HIGH     | 62 |
| MEDIUM   | 9 |
| LOW      | 1 |
| **Total**| **72** |

---

## Issue Detail

| Object | Type | Rule | Severity | Line | Description | Recommended Fix |
|--------|------|------|----------|------|-------------|-----------------|
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 34 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 48 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 54 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 54 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 55 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 55 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 55 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 56 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 63 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 77 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 82 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 82 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 82 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 83 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 90 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 104 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 110 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 110 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 111 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 111 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 111 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 112 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 120 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 127 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 133 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 138 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 138 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 141 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P005 ORDER BY in subquery / CTE (no TOP/FETCH) | LOW | 22 | ORDER BY in a subquery without TOP/FETCH is ignored by the optimizer and misleads the reader. | Remove the ORDER BY from the subquery; apply it only to the outermost query. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P006 Implicit transaction (no explicit BEGIN/COMMIT) | MEDIUM | N/A | DML outside an explicit transaction runs in autocommit mode, causing many small transactions and potential log contention. | Wrap batch DML in explicit BEGIN TRANSACTION / COMMIT TRANSACTION. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P007 DISTINCT used as a JOIN fix | MEDIUM | 39 | Frequent DISTINCT usage often hides a cartesian/fan-out join problem. | Review join cardinality; use GROUP BY only where aggregation is intended. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P007 DISTINCT used as a JOIN fix | MEDIUM | 68 | Frequent DISTINCT usage often hides a cartesian/fan-out join problem. | Review join cardinality; use GROUP BY only where aggregation is intended. |
| dbo.usp_load_bronze_to_silver | stored_procedure | P007 DISTINCT used as a JOIN fix | MEDIUM | 95 | Frequent DISTINCT usage often hides a cartesian/fan-out join problem. | Review join cardinality; use GROUP BY only where aggregation is intended. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 36 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 42 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 48 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 54 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 59 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 59 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 60 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 60 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 60 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 61 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 63 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 68 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 68 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 68 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 69 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 71 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 74 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 76 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 80 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 87 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 94 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 98 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 104 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 112 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 113 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 121 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 122 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 128 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 129 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 129 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P003 Scalar UDF in WHERE / SELECT | HIGH | 133 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.usp_load_silver_to_gold | stored_procedure | P006 Implicit transaction (no explicit BEGIN/COMMIT) | MEDIUM | N/A | DML outside an explicit transaction runs in autocommit mode, causing many small transactions and potential log contention. | Wrap batch DML in explicit BEGIN TRANSACTION / COMMIT TRANSACTION. |
| dbo.usp_load_silver_to_gold | stored_procedure | P007 DISTINCT used as a JOIN fix | MEDIUM | 74 | Frequent DISTINCT usage often hides a cartesian/fan-out join problem. | Review join cardinality; use GROUP BY only where aggregation is intended. |
| dbo.usp_load_silver_to_gold | stored_procedure | P007 DISTINCT used as a JOIN fix | MEDIUM | 87 | Frequent DISTINCT usage often hides a cartesian/fan-out join problem. | Review join cardinality; use GROUP BY only where aggregation is intended. |
| dbo.uspLogError | stored_procedure | P006 Implicit transaction (no explicit BEGIN/COMMIT) | MEDIUM | N/A | DML outside an explicit transaction runs in autocommit mode, causing many small transactions and potential log contention. | Wrap batch DML in explicit BEGIN TRANSACTION / COMMIT TRANSACTION. |
| dbo.fn_date_key | function | P003 Scalar UDF in WHERE / SELECT | HIGH | 1 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.fn_normalize_text | function | P003 Scalar UDF in WHERE / SELECT | HIGH | 1 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.fn_should_load | function | P003 Scalar UDF in WHERE / SELECT | HIGH | 1 | Scalar UDFs called per-row prevent parallelism and degrade query plans. | Inline the logic as a derived column or convert to an inline TVF. |
| dbo.ufnGetAllCategories | function | P006 Implicit transaction (no explicit BEGIN/COMMIT) | MEDIUM | N/A | DML outside an explicit transaction runs in autocommit mode, causing many small transactions and potential log contention. | Wrap batch DML in explicit BEGIN TRANSACTION / COMMIT TRANSACTION. |

---

## Issues by Rule

### P003 — Scalar UDF in WHERE / SELECT (HIGH)

**Description:** Scalar UDFs called per-row prevent parallelism and degrade query plans.  
**Recommended fix:** Inline the logic as a derived column or convert to an inline TVF.

Affected objects:
- `dbo.usp_load_bronze_to_silver` (line 34)
- `dbo.usp_load_bronze_to_silver` (line 48)
- `dbo.usp_load_bronze_to_silver` (line 54)
- `dbo.usp_load_bronze_to_silver` (line 54)
- `dbo.usp_load_bronze_to_silver` (line 55)
- `dbo.usp_load_bronze_to_silver` (line 55)
- `dbo.usp_load_bronze_to_silver` (line 55)
- `dbo.usp_load_bronze_to_silver` (line 56)
- `dbo.usp_load_bronze_to_silver` (line 63)
- `dbo.usp_load_bronze_to_silver` (line 77)
- `dbo.usp_load_bronze_to_silver` (line 82)
- `dbo.usp_load_bronze_to_silver` (line 82)
- `dbo.usp_load_bronze_to_silver` (line 82)
- `dbo.usp_load_bronze_to_silver` (line 83)
- `dbo.usp_load_bronze_to_silver` (line 90)
- `dbo.usp_load_bronze_to_silver` (line 104)
- `dbo.usp_load_bronze_to_silver` (line 110)
- `dbo.usp_load_bronze_to_silver` (line 110)
- `dbo.usp_load_bronze_to_silver` (line 111)
- `dbo.usp_load_bronze_to_silver` (line 111)
- `dbo.usp_load_bronze_to_silver` (line 111)
- `dbo.usp_load_bronze_to_silver` (line 112)
- `dbo.usp_load_bronze_to_silver` (line 120)
- `dbo.usp_load_bronze_to_silver` (line 127)
- `dbo.usp_load_bronze_to_silver` (line 133)
- `dbo.usp_load_bronze_to_silver` (line 138)
- `dbo.usp_load_bronze_to_silver` (line 138)
- `dbo.usp_load_bronze_to_silver` (line 141)
- `dbo.usp_load_silver_to_gold` (line 36)
- `dbo.usp_load_silver_to_gold` (line 42)
- `dbo.usp_load_silver_to_gold` (line 48)
- `dbo.usp_load_silver_to_gold` (line 54)
- `dbo.usp_load_silver_to_gold` (line 59)
- `dbo.usp_load_silver_to_gold` (line 59)
- `dbo.usp_load_silver_to_gold` (line 60)
- `dbo.usp_load_silver_to_gold` (line 60)
- `dbo.usp_load_silver_to_gold` (line 60)
- `dbo.usp_load_silver_to_gold` (line 61)
- `dbo.usp_load_silver_to_gold` (line 63)
- `dbo.usp_load_silver_to_gold` (line 68)
- `dbo.usp_load_silver_to_gold` (line 68)
- `dbo.usp_load_silver_to_gold` (line 68)
- `dbo.usp_load_silver_to_gold` (line 69)
- `dbo.usp_load_silver_to_gold` (line 71)
- `dbo.usp_load_silver_to_gold` (line 74)
- `dbo.usp_load_silver_to_gold` (line 76)
- `dbo.usp_load_silver_to_gold` (line 80)
- `dbo.usp_load_silver_to_gold` (line 87)
- `dbo.usp_load_silver_to_gold` (line 94)
- `dbo.usp_load_silver_to_gold` (line 98)
- `dbo.usp_load_silver_to_gold` (line 104)
- `dbo.usp_load_silver_to_gold` (line 112)
- `dbo.usp_load_silver_to_gold` (line 113)
- `dbo.usp_load_silver_to_gold` (line 121)
- `dbo.usp_load_silver_to_gold` (line 122)
- `dbo.usp_load_silver_to_gold` (line 128)
- `dbo.usp_load_silver_to_gold` (line 129)
- `dbo.usp_load_silver_to_gold` (line 129)
- `dbo.usp_load_silver_to_gold` (line 133)
- `dbo.fn_date_key` (line 1)
- `dbo.fn_normalize_text` (line 1)
- `dbo.fn_should_load` (line 1)

### P005 — ORDER BY in subquery / CTE (no TOP/FETCH) (LOW)

**Description:** ORDER BY in a subquery without TOP/FETCH is ignored by the optimizer and misleads the reader.  
**Recommended fix:** Remove the ORDER BY from the subquery; apply it only to the outermost query.

Affected objects:
- `dbo.usp_load_bronze_to_silver` (line 22)

### P006 — Implicit transaction (no explicit BEGIN/COMMIT) (MEDIUM)

**Description:** DML outside an explicit transaction runs in autocommit mode, causing many small transactions and potential log contention.  
**Recommended fix:** Wrap batch DML in explicit BEGIN TRANSACTION / COMMIT TRANSACTION.

Affected objects:
- `dbo.usp_load_bronze_to_silver` (line N/A)
- `dbo.usp_load_silver_to_gold` (line N/A)
- `dbo.uspLogError` (line N/A)
- `dbo.ufnGetAllCategories` (line N/A)

### P007 — DISTINCT used as a JOIN fix (MEDIUM)

**Description:** Frequent DISTINCT usage often hides a cartesian/fan-out join problem.  
**Recommended fix:** Review join cardinality; use GROUP BY only where aggregation is intended.

Affected objects:
- `dbo.usp_load_bronze_to_silver` (line 39)
- `dbo.usp_load_bronze_to_silver` (line 68)
- `dbo.usp_load_bronze_to_silver` (line 95)
- `dbo.usp_load_silver_to_gold` (line 74)
- `dbo.usp_load_silver_to_gold` (line 87)
