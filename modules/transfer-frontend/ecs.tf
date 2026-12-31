locals {
  app_port = 9000
  cpu      = var.environment == "intg" ? "512" : "1024"
  memory   = var.environment == "intg" ? "1024" : "4096"
}

resource "aws_ecs_cluster" "frontend_ecs" {
  name = "frontend_${var.environment}"

  tags = merge(
    var.common_tags,
    tomap(
      { "Name" = "frontend_${var.environment}" }
    )
  )
}

data "aws_caller_identity" "current" {}

resource "aws_ecs_task_definition" "frontend_task" {
  family                   = "${var.app_name}-${var.environment}"
  execution_role_arn       = aws_iam_role.frontend_ecs_execution.arn
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = local.cpu
  memory                   = local.memory
  container_definitions    = jsonencode(local.all_containers)
  task_role_arn            = aws_iam_role.frontend_ecs_task.arn
  dynamic "volume" {
    for_each = var.enable_wiz_sensor ? [1] : []
    content {
      name                = "sensor-host-store"
      configure_at_launch = false
      host_path           = null
    }
  }
  tags = merge(
    var.common_tags,
    tomap(
      { "Name" = "${var.app_name}-task-definition" }
    )
  )
}

resource "aws_ecs_service" "frontend_service" {
  name                              = "${var.app_name}_service_${var.environment}"
  cluster                           = aws_ecs_cluster.frontend_ecs.id
  task_definition                   = aws_ecs_task_definition.frontend_task.arn
  desired_count                     = 1
  launch_type                       = "FARGATE"
  health_check_grace_period_seconds = "360"

  # Stop ECS endlessly cycling new tasks when a deployment's tasks repeatedly
  # fail to start/stabilise (e.g. missing env var). After enough failures ECS
  # rolls back to the last known good task definition
  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  network_configuration {
    security_groups  = [aws_security_group.ecs_tasks.id]
    subnets          = var.private_subnets_ecs
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.alb_target_group_arn
    container_name   = var.app_name
    container_port   = 9000
  }

  depends_on = [var.alb_target_group_arn]
}


resource "aws_iam_role" "frontend_ecs_execution" {
  name               = "frontend_ecs_execution_role_${var.environment}"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume_role.json

  tags = merge(
    var.common_tags,
    tomap(
      { "Name" = "api-ecs-execution-iam-role-${var.environment}" }
    )
  )
}

resource "aws_iam_role" "frontend_ecs_task" {
  name               = "frontend_ecs_task_role_${var.environment}"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume_role.json

  tags = merge(
    var.common_tags,
    tomap(
      { "Name" = "api-ecs-task-iam-role-${var.environment}" }
    )
  )
}

resource "aws_secretsmanager_secret" "wiz_registry_credentials" {
  name       = "wiz-registry-creds-${var.environment}"
  kms_key_id = var.encryption_kms_key_arn
}

resource "aws_secretsmanager_secret_version" "wiz_registry_credentials_values" {
  secret_id = aws_secretsmanager_secret.wiz_registry_credentials.id
  secret_string = jsonencode({
    "username" : "placeholder",
    "password" : "placeholder"
  })

  lifecycle {
    ignore_changes = [secret_string]
  }
}

resource "aws_secretsmanager_secret" "wiz_sensor_service_account" {
  name       = "wiz-sensor-service-acct-${var.environment}"
  kms_key_id = var.encryption_kms_key_arn
}

resource "aws_secretsmanager_secret_version" "wiz_sensor_service_account_values" {
  secret_id = aws_secretsmanager_secret.wiz_sensor_service_account.id
  secret_string = jsonencode({
    "WIZ_API_CLIENT_ID" : "placeholder",
    "WIZ_API_CLIENT_SECRET" : "placeholder"
  })

  lifecycle {
    ignore_changes = [secret_string]
  }
}

data "aws_iam_policy_document" "wiz_secrets_access_policy" {
  version = "2012-10-17"

  statement {
    effect  = "Allow"
    actions = ["secretsmanager:GetSecretValue"]

    resources = [
      aws_secretsmanager_secret.wiz_registry_credentials.arn,
      aws_secretsmanager_secret.wiz_sensor_service_account.arn
    ]
  }
}

resource "aws_iam_policy" "wiz_secrets_access_policy" {
  name   = "wiz-secrets-access-policy-${var.environment}"
  policy = data.aws_iam_policy_document.wiz_secrets_access_policy.json
}

resource "aws_iam_role_policy_attachment" "wiz_secrets_access" {
  count      = var.enable_wiz_sensor ? 1 : 0
  role       = aws_iam_role.frontend_ecs_execution.name
  policy_arn = aws_iam_policy.wiz_secrets_access_policy.arn
}

data "aws_iam_policy_document" "ecs_assume_role" {
  version = "2012-10-17"

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}

data "aws_iam_policy_document" "sns_notifications_publish" {
  statement {
    actions   = ["sns:Publish"]
    resources = [var.notification_sns_topic_arn]
  }
}

resource "aws_iam_policy" "frontend_kms_key_use" {
  name   = "TDRFrontendKMSKeyUsePolicy${title(var.environment)}"
  policy = data.aws_iam_policy_document.frontend_kms_key_use.json
}

resource "aws_iam_role_policy_attachment" "frontend_ecs_task_kms_key_use" {
  role       = aws_iam_role.frontend_ecs_task.name
  policy_arn = aws_iam_policy.frontend_kms_key_use.arn
}

resource "aws_iam_role_policy_attachment" "frontend_ecs_execution_kms_key_use" {
  count      = var.enable_wiz_sensor ? 1 : 0
  role       = aws_iam_role.frontend_ecs_execution.name
  policy_arn = aws_iam_policy.frontend_kms_key_use.arn
}

data "aws_iam_policy_document" "frontend_kms_key_use" {
  statement {
    actions = [
      "kms:Decrypt",
      "kms:GenerateDataKey"
    ]
    resources = [var.encryption_kms_key_arn]
  }
}

resource "aws_iam_policy" "frontend_sns_notifications_publish" {
  name   = "TDRFrontendSNSPublishPolicy${title(var.environment)}"
  policy = data.aws_iam_policy_document.sns_notifications_publish.json
}

resource "aws_iam_role_policy_attachment" "frontend_ecs_task_sns_publish" {
  role       = aws_iam_role.frontend_ecs_task.name
  policy_arn = aws_iam_policy.frontend_sns_notifications_publish.arn
}

data "aws_iam_policy_document" "frontend_step_functions_start_execution" {
  statement {
    actions = ["states:StartExecution"]
    resources = [
      var.backend_checks_state_machine_arn,
      var.draft_metadata_state_machine_arn,
      var.export_state_machine_arn
    ]
  }
}

resource "aws_iam_policy" "frontend_step_functions_start_execution" {
  name   = "TDRFrontendStepFunctionsExecutionPolicy${title(var.environment)}"
  policy = data.aws_iam_policy_document.frontend_step_functions_start_execution.json
}

resource "aws_iam_role_policy_attachment" "frontend_ecs_task_step_functions_start_execution" {
  role       = aws_iam_role.frontend_ecs_task.name
  policy_arn = aws_iam_policy.frontend_step_functions_start_execution.arn
}

resource "aws_iam_role_policy_attachment" "frontend_ecs_task_xray" {
  role       = aws_iam_role.frontend_ecs_task.name
  policy_arn = "arn:aws:iam::aws:policy/AWSXrayFullAccess"
}

resource "aws_iam_role_policy_attachment" "frontend_ecs_task_ecs_execution" {
  role       = aws_iam_role.frontend_ecs_task.name
  policy_arn = aws_iam_policy.frontend_ecs_execution.arn
}

resource "aws_iam_role_policy_attachment" "frontend_ecs_execution_ssm" {
  role       = aws_iam_role.frontend_ecs_execution.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMReadOnlyAccess"
}

resource "aws_iam_role_policy_attachment" "frontend_ecs_execution" {
  role       = aws_iam_role.frontend_ecs_execution.name
  policy_arn = aws_iam_policy.frontend_ecs_execution.arn
}

resource "aws_iam_policy" "frontend_ecs_execution" {
  name   = "frontend_ecs_execution_policy_${var.environment}"
  path   = "/"
  policy = data.aws_iam_policy_document.frontend_ecs_execution.json
}

resource "aws_iam_policy" "frontend_internal_s3_buckets" {
  name = "TDRFrontendEcsInternalS3Buckets${title(var.environment)}"
  policy = templatefile(
    "modules/transfer-frontend/templates/internal_s3_buckets_policy.json.tpl", {
      environment                 = var.environment,
      titleEnvironment            = title(var.environment),
      account                     = data.aws_caller_identity.current.account_id,
      kms_bucket_key_arns         = var.internal_s3_kms_keys
      draft_metadata_bucket_name  = var.draft_metadata_s3_bucket_name
      transfer_errors_bucket_name = var.transfer_errors_s3_bucket_name
  })
}

resource "aws_iam_role_policy_attachment" "frontend_internal_s3_buckets" {
  role       = aws_iam_role.frontend_ecs_task.name
  policy_arn = aws_iam_policy.frontend_internal_s3_buckets.arn
}


data "aws_ssm_parameter" "mgmt_account_number" {
  name = "/mgmt/management_account"
}

data "aws_iam_policy_document" "frontend_ecs_execution" {
  statement {
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:GetDownloadUrlForLayer"
    ]
    resources = concat(
      [
        "${aws_cloudwatch_log_group.frontend_log_group.arn}:*",
        "arn:aws:ecr:eu-west-2:${data.aws_ssm_parameter.mgmt_account_number.value}:repository/transfer-frontend",
        "arn:aws:logs:eu-west-2:${data.aws_caller_identity.current.account_id}:log-group:/aws/events/ecs-task-events-${var.environment}:*",
        var.aws_guardduty_ecr_arn
      ],
      var.enable_otel ? [
        "${aws_cloudwatch_log_group.aws-otel-collector[0].arn}:*",
        "arn:aws:ecr:eu-west-2:${data.aws_ssm_parameter.mgmt_account_number.value}:repository/aws-otel-collector",
        "arn:aws:logs:eu-west-2:${data.aws_caller_identity.current.account_id}:log-group:/aws/ecs/application/metrics:log-stream:otel-stream-*"
      ] : []
    )
  }
  statement {
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }
}
