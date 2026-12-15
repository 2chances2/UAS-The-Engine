#!/usr/bin/env bash
# Compatibility alias; the current implementation is evoxtv.sh.
set -eu
exec bash "$(dirname "$0")/evoxtv.sh" "$@"
