#!/usr/bin/env bash
# Start a pod from a profile and wait until the model answers.
# Usage: scripts/up.sh <profile> [extra terraform args], e.g. scripts/up.sh qwen4-h200 -var cloud=SECURE
source "$(dirname "$0")/common.sh"
need_key
profile="${1:?Usage: scripts/up.sh <profile>. Profiles: $(ls "$ROOT/profiles" | sed 's/.tfvars//' | tr '\n' ' ')}"
shift
vars="$ROOT/profiles/$profile.tfvars"
[[ -f "$vars" ]] || { echo "No profile $vars" >&2; exit 1; }

tf init -input=false >/dev/null
echo "$profile" > "$TF_DIR/.profile"
tf apply -auto-approve -var-file="$vars" "$@"
endpoint
echo "Waiting for $MODEL at $URL (large models take 10 to 20 minutes to download) ..."
for _ in $(seq 1 120); do
  if curl -sf -H "Authorization: Bearer $KEY" "$URL/models" >/dev/null; then
    echo "Ready. Run scripts/bench.sh, and scripts/down.sh when finished."
    exit 0
  fi
  sleep 15
done
echo "Not ready after 30 minutes. Check the pod logs in the RunPod console." >&2
exit 1
