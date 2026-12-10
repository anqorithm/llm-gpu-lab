#!/usr/bin/env bash
# Start the pod and wait until the model answers.
set -euo pipefail
cd "$(dirname "$0")"
: "${RUNPOD_API_KEY:?Set RUNPOD_API_KEY first}"
terraform init -input=false >/dev/null
terraform apply -auto-approve "$@"
url=$(terraform output -raw base_url)
key=$(terraform output -raw api_key)
echo "Waiting for the model to load at $url ..."
for _ in $(seq 1 120); do
  if curl -sf -H "Authorization: Bearer $key" "$url/models" >/dev/null; then
    echo "Ready: $url (model name: qwen4)"
    exit 0
  fi
  sleep 15
done
echo "Not ready after 30 minutes; check the pod logs in the RunPod console." >&2
exit 1
