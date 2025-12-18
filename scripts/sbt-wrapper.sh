#!/usr/bin/env bash
set -euo pipefail

if [ -z "${JAVA_HOME:-}" ]; then
  echo "JAVA_HOME is not set" >&2
  exit 1
fi

# runtimeInputs に入った sbt を呼ぶ（PATH 経由で解決される）
exec sbt -java-home "$JAVA_HOME" "$@"
