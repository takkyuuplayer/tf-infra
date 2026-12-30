locals {
  github_repos = toset([
    "aws-provisioning",
    "cloudflare-exercise",
    "go-exercise",
    "homepage5",
    "rb-exercise",
    "rs-exercise",
    "tf-infra",
    "ts-exercise",
  ])

  required_checks = {
    aws-provisioning = ["ci"]
    homepage5        = ["build"]
    rs-exercise      = ["lint", "test"]
    tf-infra         = ["CI"]
  }
}

resource "github_repository" "repos" {
  for_each = local.github_repos

  name                        = each.key
  allow_auto_merge            = true
  allow_merge_commit          = false
  allow_rebase_merge          = false
  allow_squash_merge          = true
  squash_merge_commit_title   = "PR_TITLE"
  squash_merge_commit_message = "BLANK"
  delete_branch_on_merge      = true
  has_issues                  = true
  has_projects                = true
  has_wiki                    = true

  security_and_analysis {
    secret_scanning {
      status = "enabled"
    }

    secret_scanning_push_protection {
      status = "enabled"
    }
  }

  lifecycle {
    ignore_changes = [description, merge_commit_title, merge_commit_message]
  }
}

import {
  for_each = local.github_repos
  to       = github_repository.repos[each.key]
  id       = each.key
}

resource "github_repository_ruleset" "main" {
  for_each = local.github_repos

  name        = "main"
  repository  = each.key
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["~DEFAULT_BRANCH"]
      exclude = []
    }
  }

  rules {
    deletion         = true
    non_fast_forward = true

    dynamic "required_status_checks" {
      for_each = try([local.required_checks[each.key]], [])

      content {
        dynamic "required_check" {
          for_each = required_status_checks.value

          content {
            context        = required_check.value
            integration_id = 15368 # GitHub Actions
          }
        }
      }
    }

    pull_request {
      allowed_merge_methods           = ["squash"]
      dismiss_stale_reviews_on_push   = false
      require_code_owner_review       = false
      required_approving_review_count = 0
    }
  }
}

resource "github_workflow_repository_permissions" "repos" {
  for_each = local.github_repos

  repository                   = each.key
  default_workflow_permissions = "read"
}

import {
  for_each = local.github_repos
  to       = github_workflow_repository_permissions.repos[each.key]
  id       = each.key
}
