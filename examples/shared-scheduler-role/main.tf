resource "random_pet" "suffix" {}

data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}

# Single IAM role used by EventBridge Scheduler to invoke every scheduler lambda
resource "aws_iam_role" "scheduler" {
  name = var.scheduler_role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Action    = "sts:AssumeRole"
        Principal = { Service = "scheduler.amazonaws.com" }
      },
    ]
  })
}

resource "aws_iam_role_policy" "scheduler" {
  name = "invoke-scheduler-lambdas"
  role = aws_iam_role.scheduler.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "lambda:InvokeFunction"
        Resource = "arn:${data.aws_partition.current.partition}:lambda:*:${data.aws_caller_identity.current.account_id}:function:*-${random_pet.suffix.id}"
      },
    ]
  })
}

module "multi_schedulers" {
  source = "../.."

  schedulers = {
    aws-resources-stop = {
      name                = "stop-at-night-${random_pet.suffix.id}"
      schedule_action     = "stop"
      schedule_expression = "cron(0 22 ? * MON-FRI *)" # UTC+00:00
      ec2_schedule        = true
      # The role ARN must be known at plan time, build it from the role name
      custom_scheduler_iam_role_arn = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:role/${var.scheduler_role_name}"
    }
    aws-resources-start = {
      name                          = "start-at-morning-${random_pet.suffix.id}"
      schedule_action               = "start"
      schedule_expression           = "cron(0 6 ? * MON-FRI *)" # UTC+00:00
      autoscaling_schedule          = true
      instance_waiter_delay         = 10
      instance_waiter_max_attempts  = 30
      custom_scheduler_iam_role_arn = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:role/${var.scheduler_role_name}"
    }
  }

  depends_on = [aws_iam_role_policy.scheduler]
}
