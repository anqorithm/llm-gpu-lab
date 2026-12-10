terraform {
  required_providers {
    runpod = { source = "runpod/runpod" }
    random = { source = "hashicorp/random" }
  }
}

# The API key comes from the RUNPOD_API_KEY environment variable, never from a file.
provider "runpod" {}

variable "model" {
  description = "Hugging Face model id served by vLLM."
  type        = string
  default     = "Qwen/Qwen4-35B-A3B"
}

variable "gpu_type_id" {
  type    = string
  default = "NVIDIA H200"
}

variable "cloud" {
  description = "COMMUNITY is cheaper (strangers' hosts, no client code). SECURE is RunPod's own data centres."
  type        = string
  default     = "COMMUNITY"
}

variable "max_context" {
  type    = number
  default = 131072
}

# Key that protects the public vLLM endpoint.
resource "random_password" "vllm_key" {
  length  = 40
  special = false
}

resource "runpod_pod" "llm" {
  name        = "h200-qwen4"
  cloud       = var.cloud
  gpu_type_id = var.gpu_type_id
  gpu_count   = 1
  image       = "vllm/vllm-openai:latest"
  disk        = 200
  ports       = ["8000/http"]

  args = join(" ", [
    "--model ${var.model}",
    "--served-model-name qwen4",
    "--max-model-len ${var.max_context}",
    "--gpu-memory-utilization 0.92",
    "--enable-prefix-caching",
    "--host 0.0.0.0 --port 8000",
  ])

  env = {
    VLLM_API_KEY = random_password.vllm_key.result
  }
}

output "pod_id" {
  value = runpod_pod.llm.id
}

output "base_url" {
  value = "https://${runpod_pod.llm.id}-8000.proxy.runpod.net/v1"
}

output "api_key" {
  value     = random_password.vllm_key.result
  sensitive = true
}
