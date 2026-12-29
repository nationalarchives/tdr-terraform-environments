# Uncomment the next four SSM parameters only when creating a new environment or recovering an environment into a new account
#
# import {
#   to = module.reporting_lambda_ssm_parameters.aws_ssm_parameter.ssm_parameter_ignore_value["/<env>/slack/tdr_reporting/channel_id"]
#   id = "/<env>/slack/tdr_reporting/channel_id"
# }
#
# import {
#   to = module.bau_slack_channel_ssm_parameter.aws_ssm_parameter.ssm_parameter_ignore_value["/<env>/slack/bau/webhook"]
#   id = "/<env>/slack/bau/webhook"
# }
#
# import {
#   to = module.transfers_slack_channel_ssm_parameter.aws_ssm_parameter.ssm_parameter_ignore_value["/<env>/slack/transfers/webhook"]
#   id = "/<env>/slack/transfers/webhook"
# }
#
# import {
#   to = module.admin_action_alert_channel_ssm_parameter.aws_ssm_parameter.ssm_parameter_ignore_value["/<env>/slack/admin_action_alert/webhook"]
#   id = "/<env>/slack/admin_action_alert/webhook"
# }

# Uncomment the parameters below for a one-time import into an existing environment, or when creating a new environment / recovering an
# environment into a new account
#
# import {
#   to = module.aws_sso_export_roles_ssm_parameters.aws_ssm_parameter.ssm_parameter_ignore_value["/<env>/admin_role"]
#   id = "/<env>/admin_role"
# }
#
# import {
#   to = module.aws_sso_export_roles_ssm_parameters.aws_ssm_parameter.ssm_parameter_ignore_value["/<env>/export_role"]
#   id = "/<env>/export_role"
# }
#
# import {
#   to = module.cost_centre_ssm_parameter.aws_ssm_parameter.ssm_parameter_ignore_value["/mgmt/cost_centre"]
#   id = "/mgmt/cost_centre"
# }
#
# import {
#   to = module.workflow_pat_ssm_parameter.aws_ssm_parameter.ssm_parameter_ignore_value["/mgmt/workflow_pat"]
#   id = "/mgmt/workflow_pat"
# }
#
# import {
#   to = module.management_account_ssm_parameter.aws_ssm_parameter.ssm_parameter_ignore_value["/mgmt/management_account"]
#   id = "/mgmt/management_account"
# }
#
# import {
#   to = module.slack_notification_webhook_ssm_parameter.aws_ssm_parameter.ssm_parameter_ignore_value["/<env>/slack/notification/webhook"]
#   id = "/<env>/slack/notification/webhook"
# }
#
# import {
#   to = module.slack_judgment_webhook_ssm_parameter.aws_ssm_parameter.ssm_parameter_ignore_value["/<env>/slack/judgment/webhook"]
#   id = "/<env>/slack/judgment/webhook"
# }
#
# import {
#   to = module.slack_standard_webhook_ssm_parameter.aws_ssm_parameter.ssm_parameter_ignore_value["/<env>/slack/standard/webhook"]
#   id = "/<env>/slack/standard/webhook"
# }
#
# import {
#   to = module.slack_notifications_webhook_ssm_parameter.aws_ssm_parameter.ssm_parameter_ignore_value["/<env>/slack/notifications/webhook"]
#   id = "/<env>/slack/notifications/webhook"
# }
#
# import {
#   to = module.slack_export_webhook_ssm_parameter.aws_ssm_parameter.ssm_parameter_ignore_value["/<env>/slack/export/webhook"]
#   id = "/<env>/slack/export/webhook"
# }
#
# import {
#   to = module.slack_dev_notifications_webhook_ssm_parameter.aws_ssm_parameter.ssm_parameter_ignore_value["/<env>/slack/dev_notifications/webhook"]
#   id = "/<env>/slack/dev_notifications/webhook"
# }
#
# import {
#   to = module.slack_release_webhook_ssm_parameter.aws_ssm_parameter.ssm_parameter_ignore_value["/<env>/slack/release/webhook"]
#   id = "/<env>/slack/release/webhook"
# }
#
# import {
#   to = module.keycloak_rotate_secrets_client_secret_ssm_parameter.aws_ssm_parameter.ssm_parameter_ignore_value["/<env>/keycloak/rotate_secrets_client/secret"]
#   id = "/<env>/keycloak/rotate_secrets_client/secret"
# }
