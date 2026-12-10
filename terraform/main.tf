# Key that protects the public vLLM endpoint.
resource "random_password" "api_key" {
  length  = 40
  special = false
}

resource "runpod_pod" "llm" {
  name        = var.name
  cloud       = var.cloud
  gpu_type_id = var.gpu_type_id
  gpu_count   = var.gpu_count
  image       = var.image
  disk        = var.disk_gb
  ports       = ["8000/http"]

  args = join(" ", concat([
    "--model ${var.model}",
    "--served-model-name ${var.served_model_name}",
    "--max-model-len ${var.max_model_len}",
    "--tensor-parallel-size ${var.gpu_count}",
    "--gpu-memory-utilization 0.92",
    "--enable-prefix-caching",
    "--host 0.0.0.0",
    "--port 8000",
  ], var.extra_args))

  env = {
    VLLM_API_KEY = random_password.api_key.result
  }
}
