output "pod_id" {
  value = runpod_pod.llm.id
}

output "base_url" {
  description = "OpenAI-compatible endpoint."
  value       = "https://${runpod_pod.llm.id}-8000.proxy.runpod.net/v1"
}

output "model" {
  value = var.served_model_name
}

output "api_key" {
  value     = random_password.api_key.result
  sensitive = true
}
