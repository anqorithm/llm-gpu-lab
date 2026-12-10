# llm-gpu-lab

Rent a cloud GPU for a few hours, serve an open model on it, measure it, and delete it. One command up, one command down.

It uses Terraform with the official [RunPod provider](https://registry.terraform.io/providers/runpod/runpod/latest) and serves models with [vLLM](https://github.com/vllm-project/vllm), so every model gets the same OpenAI-compatible API.

I built it to answer one question before buying hardware: how do open models like Qwen4 and GPT-OSS perform on a big data-centre GPU, compared with a local machine like the GMKtec EVO-X2 (Ryzen AI Max+ 395)?

## Quick start

You need Terraform 1.6 or newer, a RunPod account with credit, and an API key from the RunPod console.

```bash
export RUNPOD_API_KEY=...         # never commit this

scripts/up.sh qwen4-h200          # create the GPU pod and wait for the model
scripts/status.sh                 # endpoint and state
scripts/bench.sh                  # tokens per second: 1 user, then 32 at once
scripts/down.sh                   # delete the pod; billing stops
```

Billing runs until `scripts/down.sh`. Nothing stops the pod for you.

## Profiles

Each file in `profiles/` is one GPU and model pairing.

| Profile | GPU | Model | Approx. cost |
|---|---|---|---|
| `qwen4-h200` | H200 141 GB | Qwen4 35B-A3B | $3.6/h community, $5.3/h secure |
| `gpt-oss-120b-h200` | H200 141 GB | GPT-OSS 120B | same |
| `qwen3-coder-next-h200` | H200 141 GB | Qwen3 Coder Next 80B-A3B (FP8) | same |
| `gemma4-rtx-pro-6000` | RTX PRO 6000 96 GB | Gemma 4 26B-A4B | $2.7/h secure |

To add one, copy a profile and change the GPU and the Hugging Face model id. Any variable in `terraform/variables.tf` can be overridden for a single run:

```bash
scripts/up.sh qwen4-h200 -var cloud=SECURE -var gpu_count=2
```

## Using the endpoint

```bash
URL=$(terraform -chdir=terraform output -raw base_url)
KEY=$(terraform -chdir=terraform output -raw api_key)

curl "$URL/chat/completions" -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" \
  -d '{"model":"qwen4-35b-a3b","messages":[{"role":"user","content":"Hello"}]}'
```

Any OpenAI-compatible client works with this base URL and key.

## Layout

```
profiles/     one .tfvars file per GPU and model
scripts/      up, down, status, bench
terraform/    the pod, its API key and outputs
```

## Security

- The RunPod key comes only from your shell.
- The endpoint is public, so each pod gets a random API key that Terraform generates. It stays in local state, which is never committed.
- `COMMUNITY` cloud is the default because it is cheaper, but the hosts belong to third parties. Use `-var cloud=SECURE` for anything private.

## License

MIT
