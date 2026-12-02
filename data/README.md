# Data

No experimental data exist yet (2026-12-01).

- `raw/`: immutable instrument logs exactly as recorded, one folder per session
  (`raw/<session_id>/`). They are never edited after ingest. SHA-256 checksums go in `metadata/checksums.csv`.
- `processed/`: outputs of scripts in `src/`. Every file must be reproducible from `raw/` plus a commit hash.
- `metadata/`: one JSON per flight (fields in `docs/experimental_protocol.md`, Section 8), calibration
  records, and battery-pack records.

Simulation outputs never go in this folder. Planned data license: CC BY 4.0.
