# Shared helpers. Sourced by the other scripts.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_DIR="$ROOT/terraform"

tf() { terraform -chdir="$TF_DIR" "$@"; }

need_key() {
  : "${RUNPOD_API_KEY:?Set RUNPOD_API_KEY first (export RUNPOD_API_KEY=...)}"
}

endpoint() {
  URL=$(tf output -raw base_url)
  KEY=$(tf output -raw api_key)
  MODEL=$(tf output -raw model)
}
