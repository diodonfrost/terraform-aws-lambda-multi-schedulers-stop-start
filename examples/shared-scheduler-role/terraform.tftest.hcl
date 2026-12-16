run "validate_creation" {
  command = apply

  assert {
    condition     = module.multi_schedulers.scheduler_iam_role_arn["aws-resources-stop"] == aws_iam_role.scheduler.arn
    error_message = "Stop scheduler should use the shared scheduler role"
  }

  assert {
    condition     = module.multi_schedulers.scheduler_iam_role_arn["aws-resources-start"] == aws_iam_role.scheduler.arn
    error_message = "Start scheduler should use the shared scheduler role"
  }

  assert {
    condition     = length(keys(module.multi_schedulers.scheduler_lambda_arn)) == 2
    error_message = "Two Lambda functions should be created"
  }
}
