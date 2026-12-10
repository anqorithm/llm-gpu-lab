#!/usr/bin/env bash
# Show what is running and how to connect.
source "$(dirname "$0")/common.sh"
if ! tf state list 2>/dev/null | grep -q runpod_pod; then
  echo "Nothing running."
  exit 0
fi
endpoint
echo "Model:    $MODEL"
echo "Endpoint: $URL"
echo "API key:  terraform -chdir=terraform output -raw api_key"
curl -sf -H "Authorization: Bearer $KEY" "$URL/models" >/dev/null && echo "Status:   ready" || echo "Status:   starting or down"
