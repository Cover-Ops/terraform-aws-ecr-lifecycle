output "tags" {
  description = "The mandatory tags. Pass them to your provider's default_tags so everything you build carries them."
  value       = local.tags
}

output "policy_json" {
  description = "The lifecycle policy. Preview it with aws ecr start-lifecycle-policy-preview before setting apply_policies = true."
  value       = local.policy
}

output "managed_repositories" {
  description = "Repositories that have the policy now (empty while apply_policies = false)."
  value       = keys(aws_ecr_lifecycle_policy.this)
}
