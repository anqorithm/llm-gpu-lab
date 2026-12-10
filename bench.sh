#!/usr/bin/env bash
# Quick speed test: one request, then 32 at once.
set -euo pipefail
cd "$(dirname "$0")"
url=$(terraform output -raw base_url)
key=$(terraform output -raw api_key)
req() {
  curl -s "$url/chat/completions" -H "Authorization: Bearer $key" -H "Content-Type: application/json" \
    -d '{"model":"qwen4","max_tokens":512,"messages":[{"role":"user","content":"Write a detailed explanation of how TCP congestion control works."}]}'
}
start=$(date +%s.%N); out=$(req); end=$(date +%s.%N)
tok=$(echo "$out" | python3 -c 'import json,sys;print(json.load(sys.stdin)["usage"]["completion_tokens"])')
echo "1 user: $(python3 -c "print(round($tok/($end-$start),1))") tok/s"
start=$(date +%s.%N)
for _ in $(seq 1 32); do req > /dev/null & done; wait
end=$(date +%s.%N)
echo "32 users: about $(python3 -c "print(round(32*512/($end-$start)))") tok/s in total"
