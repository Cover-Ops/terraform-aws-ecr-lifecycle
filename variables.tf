variable "project" {
  description = "Short name of the product or company, used in names and the Project tag (lowercase, digits, hyphens)."
  type        = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,30}$", var.project))
    error_message = "Use 2-31 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "environment" {
  description = "Which environment this is: production, staging or development."
  type        = string
  validation {
    condition     = contains(["production", "staging", "development"], var.environment)
    error_message = "Use production, staging or development."
  }
}

variable "owner" {
  description = "Who answers for spend on what this kit manages: a team or a person's email. Goes in the Owner tag."
  type        = string
}

variable "cost_centre" {
  description = "Cost centre or budget line for the CostCentre tag, e.g. engineering."
  type        = string
  default     = "engineering"
}

variable "repository_names" {
  description = "ECR repositories to give the policy, e.g. [\"web\", \"api\"]. They must already exist."
  type        = list(string)
  validation {
    condition     = length(var.repository_names) > 0
    error_message = "Name at least one repository."
  }
}

variable "keep_tagged" {
  description = "How many tagged images to keep per repository (the newest). Older tagged images expire."
  type        = number
  default     = 30
  validation {
    condition     = var.keep_tagged >= 1
    error_message = "Keep at least 1 image."
  }
}

variable "tag_patterns" {
  description = "Tags the keep-newest rule counts, as ECR wildcard patterns. [\"*\"] means every tag."
  type        = list(string)
  default     = ["*"]
}

variable "untagged_days" {
  description = "Expire untagged images (old builds whose tag moved on) this many days after they were pushed."
  type        = number
  default     = 7
  validation {
    condition     = var.untagged_days >= 1
    error_message = "Use 1 or more days."
  }
}

variable "apply_policies" {
  description = "Write the policy to the repositories, after which ECR deletes the images it selects. false only outputs the policy so you can preview it."
  type        = bool
  default     = false
}

variable "extra_tags" {
  description = "More tags to add to everything this kit creates."
  type        = map(string)
  default     = {}
}
