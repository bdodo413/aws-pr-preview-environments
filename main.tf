terraform {
  required_version = "~> 1.11.0"
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
  backend "s3" {}
}

variable "pr" { type = string }
variable "commit_sha" { type = string }
variable "execution_role_arn" { type = string }

resource "aws_lambda_function" "preview" {
  function_name    = "bdodo413-pr-preview-${var.pr}"
  role             = var.execution_role_arn
  runtime          = "python3.12"
  handler          = "app.handler"
  filename         = "${path.module}/app.zip"
  source_code_hash = filebase64sha256("${path.module}/app.zip")
  environment {
    variables = { COMMIT_SHA = var.commit_sha }
  }
  tags = { Project = "aws-pr-preview-environments", PullRequest = var.pr }
}

resource "aws_lambda_function_url" "preview" {
  function_name      = aws_lambda_function.preview.function_name
  authorization_type = "NONE"
}

output "url" { value = aws_lambda_function_url.preview.function_url }
