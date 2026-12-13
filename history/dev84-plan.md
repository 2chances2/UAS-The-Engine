# Proposed dev84 — connectivity and recovery
20 proposed assignments. No implementation or physical validation claimed.
| ID | Assignment |
|---|---|
| ADB-001 | Local ADB transport detection |
| ADB-002 | Explicit device target selection |
| ADB-003 | Authorization and connection verification |
| ADB-004 | Dynamic wireless TLS endpoint detection |
| ADB-005 | Pairing state recognition |
| ADB-006 | mDNS compatibility and manual fallback |
| ADB-007 | Stale connection recovery |
| SHZ-001 | Shizuku process detection |
| SHZ-002 | Native starter qualification |
| SHZ-003 | Legacy starter fallback |
| SHZ-004 | Service health and PID monitoring |
| SHZ-005 | Application authorization verification |
| SHZ-006 | Bounded automatic recovery |
| BOOT-001 | Termux:Boot delivery verification |
| BOOT-002 | TCL native auto-start verification |
| BOOT-003 | Delayed ADB availability handling |
| BOOT-004 | Current-boot receipt validation |
| UAS-001 | Connectivity agent integration |
| UAS-002 | Persistent recovery evidence |
| UAS-003 | Regression testing and release qualification |

Workflow: detect → recognize → retrieve → research → design → develop → integrate → test → repair → repeat → validate → release → improve. Keep local authorized ADB independent of dynamic TLS. No hardcoded external pairing port or forced authorization. A PID alone is not proof of client permissions; hook registration alone is not proof of reboot persistence.
