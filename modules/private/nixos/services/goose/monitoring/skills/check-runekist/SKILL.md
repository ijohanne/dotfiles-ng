---
name: check-runekist
description: Investigate Runekist scheduler availability, work queues, and execution failures.
---
# Runekist scheduler health

Start with `query` for `up{job="runekist"}`. The configured instance is `app-srv-00.rbx.fr`; service is `runekist`. A missing series and a value of zero require different investigation: use `list_targets` and check scrape errors before diagnosing application behaviour.

Use `runbooks_list` to find the generated Runekist dashboard skill and read it with `runbooks_read`. Use its real metric names and queries; do not invent scheduler metrics. Resolve variables with `label_values`, verify metric types and units with `metric_metadata`, and use rates for counters.

Compare the last 15 minutes with the previous window. Separate queue growth from execution errors and a stalled scrape. Keep range queries within 600 intervals per series, aggregate before listing individual jobs, and describe affected instances, units, evidence and uncertainty. Recommend operational changes for a human to review; this server provides read-only access.
For chest imports, check `runekist_collector_imports_outstanding`, `runekist_collector_imports_oldest_age_seconds`, `runekist_collector_imports_exhausted` and `runekist_collector_imports_recovered` on a valid fleet poll less than 180 seconds old. These gauges count retained syncs. A single exhausted recovery or a 30-minute backlog triggers RunekistChestImportIncomplete after two minutes. Compare the imports queue and database checkout time. An execution timeout can remain after a complete import. Never infer a missing import from the historical failure inventory. Use the restricted operator logs and Runekist docs/collector-row-recovery.md for human follow-up.

For capital balance delays, query `runekist_capital_import_oldest_unpublished_seconds`, `runekist_capital_import_waiting_receipts`, and `runekist_capital_import_oldest_wait_seconds` on the Roubaix PostgreSQL exporter. A growing receipt count while chest collections succeed can indicate one older capital import blocking its clan. A zero value means the monitor found no matching records. A missing series requires checking the exporter. Operators can identify the clan from a started, incomplete `capital_import_states` row with no `payout_ready_at`. Compare its cursor, the clan's `capital_projection_states` checkpoint and the recent errors for both capital workers before retrying.
