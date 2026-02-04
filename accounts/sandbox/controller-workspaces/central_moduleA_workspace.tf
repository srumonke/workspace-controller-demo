terraform {
  required_providers {
    harness = {
      source  = "harness/harness"
      version = "~> 0.34"
    }
  }
}

resource "harness_iacm_workspace" "central_moduleA" {
  name        = "sandbox-central-moduleA"
  description = "Sandbox workspace for centrally managed Module A"

  repository {
    repo_name = "workspace-controller-demo"
    branch    = "main"
    path      = "accounts/sandbox/central_moduleA"
  }

  terraform_version = "1.5.7"

  environment {
    identifier = "sandbox"
    scope      = "ACCOUNT"
  }

  lifecycle {
    prevent_destroy = true
  }
}
