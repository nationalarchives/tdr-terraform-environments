locals {

  manual_input_tag = tomap(
    {
      "ManualInput" = true
    }
  )

}

module "reporting_lambda_ssm_parameters" {
  source = "./da-terraform-modules/ssm_parameter"
  parameters = [
    {
      name        = local.tdr_reporting_slack_channel_id,
      description = "Slack channel id where reports will be sent. Value to be added manually"
      type        = "SecureString"
      value       = "To be manually added"
    }
  ]
  tags = merge(local.common_tags, local.manual_input_tag)
}

module "bau_slack_channel_ssm_parameter" {
  source = "./da-terraform-modules/ssm_parameter"
  parameters = [
    {
      name        = local.slack_bau_webhook,
      description = "Webhook for TDR BAU Developer slack channel. Value to be added manually"
      type        = "SecureString"
      value       = "To be manually added"
    }
  ]
  tags = merge(local.common_tags, local.manual_input_tag)
}

module "transfers_slack_channel_ssm_parameter" {
  source = "./da-terraform-modules/ssm_parameter"
  parameters = [
    {
      name        = local.slack_transfers_webhook,
      description = "Webhook for TDR transfers slack channel. Value to be added manually"
      type        = "SecureString"
      value       = "To be manually added"
    }
  ]
  tags = merge(local.common_tags, local.manual_input_tag)
}

module "admin_action_alert_channel_ssm_parameter" {
  source = "./da-terraform-modules/ssm_parameter"
  parameters = [
    {
      name        = local.slack_admin_action_alert_webhook,
      description = "The Slack webhook for the da-tdr-admin-action-alert notifications channel"
      type        = "SecureString"
      value       = "To be manually added"
    }
  ]
  tags = merge(local.common_tags, local.manual_input_tag)
}

module "s3_put_request_header_acl_ssm_parameter" {
  source = "./da-terraform-modules/ssm_parameter"
  parameters = [
    {
      name         = local.s3_put_request_header_acl_parameter,
      description  = "S3 put request 'ACL' header value"
      type         = "String"
      value        = "bucket-owner-full-control"
      ignore_value = true
    }
  ]
  tags = merge(local.common_tags)
}

module "s3_put_request_header_if_none_match_ssm_parameter" {
  source = "./da-terraform-modules/ssm_parameter"
  parameters = [
    {
      name         = local.s3_put_request_header_if_none_match_parameter,
      description  = "S3 put request 'If-None-Match' header value"
      type         = "String"
      value        = "*"
      ignore_value = true
    }
  ]
  tags = merge(local.common_tags)
}

module "cost_centre_ssm_parameter" {
  source = "./da-terraform-modules/ssm_parameter"
  parameters = [
    {
      name        = "/mgmt/cost_centre",
      description = "Cost centre. Value to be added manually"
      type        = "SecureString"
      value       = "placeholder"
    }
  ]
  tags = local.common_tags
}

module "workflow_pat_ssm_parameter" {
  source = "./da-terraform-modules/ssm_parameter"
  parameters = [
    {
      name        = "/mgmt/workflow_pat",
      description = "Github workflow PAT. Value to be added manually"
      type        = "SecureString"
      value       = "placeholder"
    }
  ]
  tags = local.common_tags
}

module "management_account_ssm_parameter" {
  source = "./da-terraform-modules/ssm_parameter"
  parameters = [
    {
      name        = "/mgmt/management_account",
      description = "Management account number. Value to be added manually"
      type        = "SecureString"
      value       = "placeholder"
    }
  ]
  tags = local.common_tags
}

module "slack_notification_webhook_ssm_parameter" {
  source = "./da-terraform-modules/ssm_parameter"
  parameters = [
    {
      name        = "/${local.environment}/slack/notification/webhook",
      description = "Slack notification webhook. Value to be added manually"
      type        = "SecureString"
      value       = "placeholder"
    }
  ]
  tags = local.common_tags
}

module "slack_judgment_webhook_ssm_parameter" {
  source = "./da-terraform-modules/ssm_parameter"
  parameters = [
    {
      name        = "/${local.environment}/slack/judgment/webhook",
      description = "Slack judgment webhook. Value to be added manually"
      type        = "SecureString"
      value       = "placeholder"
    }
  ]
  tags = local.common_tags
}

module "slack_standard_webhook_ssm_parameter" {
  source = "./da-terraform-modules/ssm_parameter"
  parameters = [
    {
      name        = "/${local.environment}/slack/standard/webhook",
      description = "Slack standard webhook. Value to be added manually"
      type        = "SecureString"
      value       = "placeholder"
    }
  ]
  tags = local.common_tags
}

module "slack_notifications_webhook_ssm_parameter" {
  source = "./da-terraform-modules/ssm_parameter"
  parameters = [
    {
      name        = "/${local.environment}/slack/notifications/webhook",
      description = "Slack notifications webhook. Value to be added manually"
      type        = "SecureString"
      value       = "placeholder"
    }
  ]
  tags = local.common_tags
}

module "slack_export_webhook_ssm_parameter" {
  source = "./da-terraform-modules/ssm_parameter"
  parameters = [
    {
      name        = "/${local.environment}/slack/export/webhook",
      description = "Slack export webhook. Value to be added manually"
      type        = "SecureString"
      value       = "placeholder"
    }
  ]
  tags = local.common_tags
}

module "slack_dev_notifications_webhook_ssm_parameter" {
  source = "./da-terraform-modules/ssm_parameter"
  parameters = [
    {
      name        = "/${local.environment}/slack/dev_notifications/webhook",
      description = "Slack dev notifications webhook. Value to be added manually"
      type        = "SecureString"
      value       = "placeholder"
    }
  ]
  tags = local.common_tags
}

module "slack_release_webhook_ssm_parameter" {
  source = "./da-terraform-modules/ssm_parameter"
  parameters = [
    {
      name        = "/${local.environment}/slack/release/webhook",
      description = "Slack release webhook. Value to be added manually"
      type        = "SecureString"
      value       = "placeholder"
    }
  ]
  tags = local.common_tags
}

module "keycloak_rotate_secrets_client_secret_ssm_parameter" {
  source = "./da-terraform-modules/ssm_parameter"
  parameters = [
    {
      name        = "/${local.environment}/keycloak/rotate_secrets_client/secret",
      description = "Keycloak rotate secrets client secret. Value to be added manually"
      type        = "SecureString"
      value       = "placeholder"
    }
  ]
  tags = local.common_tags
}
