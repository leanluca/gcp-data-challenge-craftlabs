# ADR 001: Identity and secrets
- Context: each workload needs access to GCP resources.
- Decision: one service account per workload, no JSON keys, secrets in Secret Manager.
- Consequence: better security, since a compromised account has limited reach; the trade-off is more permissions to manage and audit.