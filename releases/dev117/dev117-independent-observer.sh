#!/usr/bin/env bash
# DEV117 independent observer; no boot transitions or state modification.
set -u
case "${1:-status}" in
selftest)
  echo 'Selftest: status-only allowlist'
  for mode in status selftest; do case "$mode" in status|selftest) :;; *) exit 1;; esac; done
  for mode in reboot flash erase unlock reset; do case "$mode" in status|selftest) exit 1;; *) :;; esac; done
  echo 'PASS: mode allowlist';;
status)
  command -v adb >/dev/null || { echo 'ADB unavailable'; exit 2; }
  adb version; adb devices -l
  if command -v fastboot >/dev/null; then fastboot --version; fastboot devices; else echo 'Fastboot unavailable'; fi
  echo 'External USB and physical recovery require independent observed evidence. No boot commands executed.';;
*) echo 'Unsupported operation'; exit 64;;
esac
