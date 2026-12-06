#!/usr/bin/env bash
# Prints the engine version the engine/ submodule is on: its exact vX.Y.Z tag without the v. Fails when engine/ is not on
# a release tag, since an editor release is built against an engine release (ADR 0289).
set -euo pipefail
repo="$(cd "$(dirname "$0")/.." && pwd)"
tag="$(git -C "$repo/engine" describe --tags --exact-match --match 'v[0-9]*.[0-9]*.[0-9]*' 2>/dev/null || true)"
if [[ ! "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "error: engine/ ($(git -C "$repo/engine" rev-parse --short HEAD)) is not on an engine release tag vX.Y.Z" >&2
  exit 1
fi
echo "${tag#v}"
