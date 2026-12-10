#!/usr/bin/env bash
# Delete the pod so billing stops.
set -euo pipefail
cd "$(dirname "$0")"
: "${RUNPOD_API_KEY:?Set RUNPOD_API_KEY first}"
terraform destroy -auto-approve
