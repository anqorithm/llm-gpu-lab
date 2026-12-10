terraform {
  required_version = ">= 1.6"

  required_providers {
    runpod = {
      source = "runpod/runpod"
    }
    random = {
      source = "hashicorp/random"
    }
  }
}

# The API key is read from the RUNPOD_API_KEY environment variable.
provider "runpod" {}
