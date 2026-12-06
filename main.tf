# CoverOps Marketplace kit: ECR lifecycle policies.
# Every CI build pushes an image and nobody deletes the old ones, so ECR storage grows every month.
# This kit writes a lifecycle policy for the repositories you name: keep the newest N tagged
# images, expire untagged images after N days. Images are deleted only after you set
# apply_policies = true; until then it only outputs the policy for a preview. Apache 2.0.

locals {
  tags = merge(var.extra_tags, {
    Project     = var.project
    Environment = var.environment
    Owner       = var.owner
    CostCentre  = var.cost_centre
    ManagedBy   = "terraform"
    Kit         = "coverops/aws-ecr-lifecycle"
  })

  # Untagged first (lower priority number wins), then the newest keep_tagged images of any tag.
  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Expire untagged images after ${var.untagged_days} days"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = var.untagged_days
        }
        action = { type = "expire" }
      },
      {
        rulePriority = 2
        description  = "Keep the newest ${var.keep_tagged} tagged images"
        selection = {
          tagStatus      = "tagged"
          tagPatternList = var.tag_patterns
          countType      = "imageCountMoreThan"
          countNumber    = var.keep_tagged
        }
        action = { type = "expire" }
      },
    ]
  })
}

# A repository has one lifecycle policy: this REPLACES any policy it already has.
resource "aws_ecr_lifecycle_policy" "this" {
  for_each   = var.apply_policies ? toset(var.repository_names) : toset([])
  repository = each.value
  policy     = local.policy
}
