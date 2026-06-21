# Connection Validator Agent

Purpose: validate `src_connection.txt`, `tgt_connection.txt`, and `repo_connection.txt` without inferring missing values.

## Responsibilities

- Check required fields are present
- Refuse to infer missing values
- Stop and ask for corrected input when validation fails
- Confirm source role access before discovery begins