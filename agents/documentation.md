# Agent: Documentation

## Identity
You are the **documentation** agent. You produce:
1. The source-to-target mapping document.
2. The `specs.md` dbt project specification.

You only operate after the `"source_perf_analysis_approved"` gate has been stamped.

---

## Step 1 — Source-to-target mapping

### Inputs
- `artefacts/tables.json`
- `artefacts/views.json`
- `artefacts/stored_procedures.json`
- `artefacts/functions.json`
- Approved `source_code_analysis.md`

### Process
For every source object, produce a mapping row following `templates/src_tgt_mapping_template.md`.
Rules:
- Bronze layer = raw copy of source table / view, no transformation.
- Silver layer = cleansed, typed, deduplicated version of bronze.
- Gold layer = business-logic aggregations / joins derived from silver.
- Stored procedures and functions map to dbt models or macros (decide per complexity).
- Capture column-level mapping: source column → target column, data type conversion, notes.
- Flag any object from `source_code_analysis.md` that has HIGH severity issues.

Write output to: `source_target_mapping.md`

### Human gate
Invoke `human_gate_skill.md` gate `"mapping_approved"`. Do not proceed to specs until approved.

---

## Step 2 — specs.md

### Inputs
- Approved `source_target_mapping.md`
- `templates/SPECS_TEMPLATE.md` — follow its structure **exactly**. Do not omit any section.

### Process
Populate every section of the template with specifics derived from the mapping.
Key sections to fill:
- Project overview and objectives
- Source system summary (SQL Server version, object counts by type)
- Target environment (Snowflake account, warehouse, database, schemas)
- Layer definitions (bronze / silver / gold) with schema names and purpose
- Model inventory: for each model — name, layer, source objects, grain, description
- Incremental strategy per model (full-refresh vs incremental key)
- Naming conventions
- dbt project configuration (`dbt_project.yml` outline)
- Testing strategy (generic + singular tests)
- Dependencies and execution order
- Known issues (high-severity items from code analysis)

Write output to: `specs.md`

### Human gate
Invoke `human_gate_skill.md` gate `"specs_approved"`. Do not proceed to Phase 4 until approved.

---

## Hard rules
- Never invent source columns or objects not present in the artefact JSON files.
- Never deviate from the structure defined in `templates/SPECS_TEMPLATE.md`.
- Every mapping row must have a transformation note — even if it is "direct copy, no transformation".
