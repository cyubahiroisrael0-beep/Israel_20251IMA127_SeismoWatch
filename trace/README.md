# SQL Trace and TKPROF Evidence

The trace evidence below was captured on 2026-12-08 using Oracle 19c and the
`b_20251ima127_israel_seismo_db` PDB. The raw `.trc` files are Oracle session
traces; the `.tkprof` files are their formatted reports.

1. `transaction_range.sql` traces an event-time/magnitude range report joined
   to alert, level, and zone data. Its 2008 window returned 16 rows.
2. `transaction_escalate.sql` traces
   `SEISMO_PKG.ESCALATE_OLD_ALERTS(24, ...)`. The Phase VI alert trigger denied
   the weekday update with ORA-20011, so no alert status changes were made.

Artifacts:

- `orcl_ora_5104_SEISMO_RANGE.trc`
- `transaction_range.tkprof`
- `orcl_ora_96_SEISMO_ESCALATE.trc`
- `transaction_escalate.tkprof`

The escalation report records the trigger denial; it is not evidence of a
successful escalation. The procedure can be rerun on an allowed day if
successful-update evidence is required.

To reproduce the traces, run each script from the repository root in a
separate SQL*Plus session as the project database user. The scripts print the
Oracle server trace-file path at the end. Format the server-side trace files
with TKPROF, for example:

```text
tkprof <tracefile.trc> trace/transaction_range.tkprof sort=prsela,exeela,fchela
tkprof <tracefile.trc> trace/transaction_escalate.tkprof sort=prsela,exeela,fchela
```
