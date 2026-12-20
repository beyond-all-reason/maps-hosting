#!/bin/sh
# Local-only no-op stand-in for Cloud Run's /usr/local/gcp/bin/sandbox.
set -eu
[ "${1-}" = delete ] && exit 0
while [ "$1" != -- ]; do shift; done
shift
exec env -i PATH="$PATH" "$@"
