variable "name" {
  description = "Pod name shown in the RunPod console."
  type        = string
}

variable "gpu_type_id" {
  description = "RunPod GPU type, for example \"NVIDIA H200\"."
  type        = string
}

variable "gpu_count" {
  description = "Number of GPUs. vLLM splits the model across them."
  type        = number
  default     = 1
}

variable "cloud" {
  description = "COMMUNITY (cheaper, third-party hosts) or SECURE (RunPod data centres)."
  type        = string
  default     = "COMMUNITY"

  validation {
    condition     = contains(["COMMUNITY", "SECURE"], var.cloud)
    error_message = "cloud must be COMMUNITY or SECURE."
  }
}

variable "model" {
  description = "Hugging Face model id served by vLLM."
  type        = string
}

variable "served_model_name" {
  description = "Model name clients send in requests."
  type        = string
}

variable "max_model_len" {
  description = "Maximum context length in tokens."
  type        = number
  default     = 131072
}

variable "disk_gb" {
  description = "Container disk for the model weights."
  type        = number
  default     = 200
}

variable "image" {
  description = "vLLM container image."
  type        = string
  default     = "vllm/vllm-openai:latest"
}

variable "extra_args" {
  description = "Extra vLLM arguments."
  type        = list(string)
  default     = []
}
