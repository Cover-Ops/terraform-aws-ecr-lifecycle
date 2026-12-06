# Acme's two service repositories: keep the newest 30 tagged images, drop untagged ones after 7 days.
# First apply with apply_policies = false and preview; then switch it on.
locals {
  project     = "acme"
  environment = "production"
  owner       = "platform@acme.example"
}

provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = {
      Project     = local.project
      Environment = local.environment
      Owner       = local.owner
      CostCentre  = "engineering"
      ManagedBy   = "terraform"
    }
  }
}

module "ecr_lifecycle" {
  source = "../.."
  # After publishing: source = "github.com/Cover-Ops/terraform-aws-ecr-lifecycle?ref=v0.1.0"

  project          = local.project
  environment      = local.environment
  owner            = local.owner
  repository_names = ["acme-web", "acme-api"]
  apply_policies   = false
}

output "policy_json" {
  value = module.ecr_lifecycle.policy_json
}
