#!/usr/bin/env bash
# Delete the pod so billing stops.
source "$(dirname "$0")/common.sh"
need_key
[[ -f "$TF_DIR/.profile" ]] || { echo "Nothing to delete."; exit 0; }
profile=$(cat "$TF_DIR/.profile")
tf destroy -auto-approve -var-file="$ROOT/profiles/$profile.tfvars"
rm -f "$TF_DIR/.profile"
