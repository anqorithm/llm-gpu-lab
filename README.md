# runpod-h200

Experiment: rent one H200 on RunPod for a day with Terraform and serve Qwen4-35B-A3B through vLLM, to compare it with an EVO-X2.

Set the key in your shell, then start, test and stop:

    export RUNPOD_API_KEY=...
    ./up.sh                      # create the pod and wait for the model
    ./bench.sh                   # speed for 1 user and 32 users
    ./down.sh                    # delete the pod, billing stops

The endpoint is OpenAI compatible. Get the URL and key with `terraform output base_url` and `terraform output -raw api_key`.

Defaults: Community Cloud (strangers' hosts, so no client code), model `Qwen/Qwen4-35B-A3B`, 128k context. Change them with `-var`, for example `./up.sh -var cloud=SECURE`.

State stays local and is not committed. Always run `./down.sh` when done.
