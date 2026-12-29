# ADR: Event-driven CSV validation
**Context:** Store CSVs arrive at any time; bad data must not reach dashboards.
**Decision:** GCS notification -> Pub/Sub push -> private Cloud Run; row-level quarantine.
**Consequence:** Valid rows load without delay, but loads stay incomplete until rejected rows are fixed. Pub/Sub may redeliver events, so processing must be idempotent.