#!/usr/bin/env bash
# Speed test: one request alone, then N requests at once (default 32).
source "$(dirname "$0")/common.sh"
endpoint
users="${1:-32}"
max_tokens=512
body=$(printf '{"model":"%s","max_tokens":%d,"messages":[{"role":"user","content":"Explain in detail how TCP congestion control works."}]}' "$MODEL" "$max_tokens")
req() { curl -s "$URL/chat/completions" -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" -d "$body"; }
now() { python3 -c 'import time; print(time.time())'; }

t0=$(now); out=$(req); t1=$(now)
tokens=$(echo "$out" | python3 -c 'import json,sys; print(json.load(sys.stdin)["usage"]["completion_tokens"])')
echo "$MODEL, 1 user:      $(python3 -c "print(round($tokens/($t1-$t0)))") tok/s"

tmp=$(mktemp -d)
t0=$(now)
for i in $(seq 1 "$users"); do req > "$tmp/$i.json" & done
wait
t1=$(now)
total=$(cat "$tmp"/*.json | python3 -c 'import json,sys; print(sum(json.loads(l)["usage"]["completion_tokens"] for l in sys.stdin if l.strip()))')
rm -rf "$tmp"
echo "$MODEL, $users users:  $(python3 -c "print(round($total/($t1-$t0)))") tok/s in total"
