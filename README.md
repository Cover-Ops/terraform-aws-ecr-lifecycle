# ECR lifecycle policies

A CoverOps Marketplace kit. Every CI build pushes an image to ECR and nobody deletes the old ones, so the registry bill grows every month. This kit gives the repositories you name a lifecycle policy: **keep the newest 30 tagged images, expire untagged images after 7 days**. Nothing is deleted until you switch it on: the first apply only outputs the policy so you can preview what it would remove. Terraform ≥ 1.6 or OpenTofu ≥ 1.6, AWS provider 6.x. Apache 2.0.

> Status: **v0.1.0, tested on 2026-12-05**: applied, re-planned with no changes and destroyed on a sandbox AWS account (ap-south-1), nothing left behind. Run `terraform plan` before you apply it to your account.

## What it creates

| Resource | Why | Cost |
|---|---|---|
| `policy_json` output (always) | Preview what would be removed before anything is deleted | Free |
| ECR lifecycle policy per repository (only with `apply_policies = true`) | ECR then expires old images by itself, every day | Free |

**Estimated monthly cost: ₹0** (estimate, at AWS list prices: lifecycle policies are free). The saving is ECR storage at US$0.10 per GB a month: 50 builds of a 500 MB image is 25 GB, about ₹210 a month per repository.

## Mandatory tags
ECR lifecycle policies take no tags; the kit's `tags` output is `Project`, `Environment`, `Owner`, `CostCentre`, `ManagedBy` and `Kit`, for your provider's `default_tags`.

## Before you apply
1. Apply with `apply_policies = false` (the default). Nothing changes in ECR.
2. Preview per repository: `aws ecr start-lifecycle-policy-preview --repository-name acme-web --lifecycle-policy-text "$(terraform output -raw policy_json)"`, then `aws ecr get-lifecycle-policy-preview --repository-name acme-web` lists the images it would expire.
3. **A repository has one lifecycle policy: the kit replaces any it already has.** Check with `aws ecr get-lifecycle-policy --repository-name acme-web`.
4. Images that running tasks or pods still use by digest can be expired if they are older than the newest 30: raise `keep_tagged` if you roll back far.
5. Set `apply_policies = true` and apply again.

## Use

```hcl
module "ecr_lifecycle" {
  source = "github.com/Cover-Ops/terraform-aws-ecr-lifecycle?ref=v0.1.0"

  project          = "acme"
  environment      = "production"
  owner            = "platform@acme.example"
  repository_names = ["acme-web", "acme-api"]
  apply_policies   = false # true after the preview
}
```

Full example: [`examples/basic`](examples/basic).

## Inputs

| Name | Description | Default |
|---|---|---|
| `project` | Short name of the product or company, used in names and the Project tag (lowercase, digits, hyphens). | required |
| `environment` | Which environment this is: production, staging or development. | required |
| `owner` | Who answers for spend on what this kit manages: a team or a person's email. Goes in the Owner tag. | required |
| `cost_centre` | Cost centre or budget line for the CostCentre tag, e.g. engineering. | `engineering` |
| `repository_names` | ECR repositories to give the policy, e.g. ["web", "api"]. They must already exist. | required |
| `keep_tagged` | How many tagged images to keep per repository (the newest). Older tagged images expire. | `30` |
| `tag_patterns` | Tags the keep-newest rule counts, as ECR wildcard patterns. ["*"] means every tag. | `["*"]` |
| `untagged_days` | Expire untagged images (old builds whose tag moved on) this many days after they were pushed. | `7` |
| `apply_policies` | Write the policy to the repositories, after which ECR deletes the images it selects. false only outputs the policy so you can preview it. | `false` |
| `extra_tags` | More tags to add to everything this kit creates. | `{}` |

## Outputs
`tags`, `policy_json`, `managed_repositories`.

## Before you destroy
Destroy removes the lifecycle policies: images stop expiring, nothing is deleted. Images already expired are gone for good.

## Good to know
- ECR runs lifecycle policies about once a day; the first clean-up can take 24 hours.
- Want to keep release tags (e.g. `v*`) for ever? Set `tag_patterns = ["sha-*"]` so only build tags are counted and expired.

## Support
Open an issue on GitHub. Want Coverops engineers to apply it for you? See the setup service on marketplace.coverops.dev.

## Trademarks
Not affiliated with, endorsed by or sponsored by the owners of AWS, Terraform, OpenTofu and GitHub. These names are used only to describe what the kit works with; any trademarks belong to their owners.
