# Production laboratory — 2026-12-14

Physical TV ran 15 persistent SQLite scheduler fixtures and 15 ZIP metadata fixtures. All passed. These are isolated synthetic tests, not a deployed production scheduler or real firmware analysis. No actual firmware was opened beyond the prior download ZIP-format gate. Python SQLite 3.55.0 usable without standalone sqlite3 CLI. Supabase read-only query succeeded on Postgres 17.12; no UAS tables. Five firmware target 9,133,305,652 bytes. V305 staging hash verified, USB/cloud verification recorded separately. No new wave, flash, reboot, or release promotion.

[Evidence](qualification.json) · [Scheduler candidate](scheduler_candidate.py) · [ZIP inventory candidate](zip_inventory_candidate.py). Scheduler does not yet implement stale lease recovery or live dispatch; inventory reports CRC/size candidates, not cryptographic equality, and does not extract.
