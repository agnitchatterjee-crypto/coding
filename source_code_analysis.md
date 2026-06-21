# Source Code Analysis Report

_Generated: 2026-06-21T04:56:09.727030 UTC_

## Executive Summary

| Severity | Count |
|----------|-------|
| HIGH     | 0 |
| MEDIUM   | 12 |
| LOW      | 0 |
| **Total**| **12** |

---

## Issue Detail

| Object | Type | Rule | Severity | Line | Description | Recommendation |
|--------|------|------|----------|------|-------------|----------------|
| dbo.usp_load_bronze_to_silver | stored_procedure | C002 SELECT * | MEDIUM | 32 | SELECT * fetches all columns and breaks when schema changes. | Enumerate only required columns explicitly. |
| dbo.usp_load_bronze_to_silver | stored_procedure | C002 SELECT * | MEDIUM | 46 | SELECT * fetches all columns and breaks when schema changes. | Enumerate only required columns explicitly. |
| dbo.usp_load_bronze_to_silver | stored_procedure | C002 SELECT * | MEDIUM | 61 | SELECT * fetches all columns and breaks when schema changes. | Enumerate only required columns explicitly. |
| dbo.usp_load_bronze_to_silver | stored_procedure | C002 SELECT * | MEDIUM | 75 | SELECT * fetches all columns and breaks when schema changes. | Enumerate only required columns explicitly. |
| dbo.usp_load_bronze_to_silver | stored_procedure | C002 SELECT * | MEDIUM | 88 | SELECT * fetches all columns and breaks when schema changes. | Enumerate only required columns explicitly. |
| dbo.usp_load_bronze_to_silver | stored_procedure | C002 SELECT * | MEDIUM | 102 | SELECT * fetches all columns and breaks when schema changes. | Enumerate only required columns explicitly. |
| dbo.fn_date_key | function | C006 Missing error handling (no TRY/CATCH) | MEDIUM | N/A | No TRY…CATCH block found. Errors will propagate silently. | Wrap DML in BEGIN TRY / BEGIN CATCH for safe error propagation. |
| dbo.fn_normalize_text | function | C006 Missing error handling (no TRY/CATCH) | MEDIUM | N/A | No TRY…CATCH block found. Errors will propagate silently. | Wrap DML in BEGIN TRY / BEGIN CATCH for safe error propagation. |
| dbo.fn_should_load | function | C006 Missing error handling (no TRY/CATCH) | MEDIUM | N/A | No TRY…CATCH block found. Errors will propagate silently. | Wrap DML in BEGIN TRY / BEGIN CATCH for safe error propagation. |
| dbo.ufnGetAllCategories | function | C006 Missing error handling (no TRY/CATCH) | MEDIUM | N/A | No TRY…CATCH block found. Errors will propagate silently. | Wrap DML in BEGIN TRY / BEGIN CATCH for safe error propagation. |
| dbo.ufnGetCustomerInformation | function | C006 Missing error handling (no TRY/CATCH) | MEDIUM | N/A | No TRY…CATCH block found. Errors will propagate silently. | Wrap DML in BEGIN TRY / BEGIN CATCH for safe error propagation. |
| dbo.ufnGetSalesOrderStatusText | function | C006 Missing error handling (no TRY/CATCH) | MEDIUM | N/A | No TRY…CATCH block found. Errors will propagate silently. | Wrap DML in BEGIN TRY / BEGIN CATCH for safe error propagation. |

---

## Issues by Rule

### C002 — SELECT * (MEDIUM)

**Description:** SELECT * fetches all columns and breaks when schema changes.  
**Recommendation:** Enumerate only required columns explicitly.

Affected objects:
- `dbo.usp_load_bronze_to_silver` (line 32)
- `dbo.usp_load_bronze_to_silver` (line 46)
- `dbo.usp_load_bronze_to_silver` (line 61)
- `dbo.usp_load_bronze_to_silver` (line 75)
- `dbo.usp_load_bronze_to_silver` (line 88)
- `dbo.usp_load_bronze_to_silver` (line 102)

### C006 — Missing error handling (no TRY/CATCH) (MEDIUM)

**Description:** No TRY…CATCH block found. Errors will propagate silently.  
**Recommendation:** Wrap DML in BEGIN TRY / BEGIN CATCH for safe error propagation.

Affected objects:
- `dbo.fn_date_key` (line N/A)
- `dbo.fn_normalize_text` (line N/A)
- `dbo.fn_should_load` (line N/A)
- `dbo.ufnGetAllCategories` (line N/A)
- `dbo.ufnGetCustomerInformation` (line N/A)
- `dbo.ufnGetSalesOrderStatusText` (line N/A)
