locals {
  # TDR Capacity Limits
  capacity_limit_max_individual_file_size_mb = 5000
  capacity_limit_max_number_records          = 5000
  capacity_limit_max_transfer_size_mb        = 5000

  environment = terraform.workspace

  terraform_role = "arn:aws:iam::${var.tdr_account_number}:role/TDRTerraformRole${title(local.environment)}"

  terraform_role_alarm_deployer = "arn:aws:iam::${data.aws_ssm_parameter.mgmt_account_number.value}:role/TDRTerraformAlarmsDeployerRole"

  environment_full_name_map = {
    "intg"    = "integration",
    "staging" = "staging",
    "prod"    = "production"
    "dev"     = "development"
  }

  environment_full_name = local.environment_full_name_map[local.environment]

  aws_backup_local_role_name = module.tdr_configuration.terraform_config.prod["local_account_backup_role_name"]
  aws_back_up_service_role   = local.environment == "prod" ? module.aws_backup_configuration.terraform_config["aws_service_backup_role"] : ""
  aws_back_up_local_role     = local.environment == "prod" ? "arn:aws:iam::${var.tdr_account_number}:role/${local.aws_backup_local_role_name}" : ""
  aws_back_up_tags           = local.environment == "prod" ? module.tdr_configuration.terraform_config["aws_backup_daily_short_term_retain_tag"] : null

  common_tags = tomap(
    {
      "Environment"     = local.environment,
      "Owner"           = "TDR",
      "Terraform"       = true,
      "TerraformSource" = "https://github.com/nationalarchives/tdr-terraform-environments",
      "CostCentre"      = module.global_parameters.cost_centre
    }
  )
  database_availability_zones = ["eu-west-2a", "eu-west-2b"]

  database_availability_zone = "eu-west-2a"

  database_allocated_storage = local.environment == "intg" ? 60 : 70

  database_ca_cert_identifier = "rds-ca-rsa2048-g1"

  external_notifications_topic = "tdr-external-notifications-${local.environment}"

  region = "eu-west-2"

  dns_zone_id = data.aws_route53_zone.tdr_dns_zone.zone_id

  dns_zone_name_trimmed = trimsuffix(data.aws_route53_zone.tdr_dns_zone.name, ".")

  environment_domain = local.environment == "prod" ? "${var.project}.${var.domain}" : "${var.project}-${local.environment_full_name}.${var.domain}"

  s3_endpoint = "https://s3.eu-west-2.amazonaws.com"

  upload_domain = "upload.${local.environment_domain}"

  local_dev_frontend_url = "https://app.tdr-local.nationalarchives.gov.uk:9000"

  sharepoint_domain = "https://*.sharepoint.com"

  upload_cors_urls = local.environment == "intg" ? [module.frontend.frontend_url, local.local_dev_frontend_url, local.sharepoint_domain] : [module.frontend.frontend_url, local.sharepoint_domain]

  developer_ip_list = split(",", module.global_parameters.developer_ips)

  trusted_ip_list = split(",", module.global_parameters.trusted_ips)

  ip_allowlist = concat(local.developer_ip_list, local.trusted_ip_list)

  ip_blocked_list = module.tdr_configuration.terraform_config["ip_blocked_list"]

  region_allowed_ips = module.global_parameters.regional_allowed_ips

  ecr_account_number = local.environment == "sbox" ? data.aws_caller_identity.current.account_id : data.aws_ssm_parameter.mgmt_account_number.value

  user_session_timeout_mins = 180

  keycloak_auth_url = "https://auth.${local.dns_zone_name_trimmed}"

  keycloak_backend_checks_secret_name            = "/${local.environment}/keycloak/backend_checks_client/secret"
  keycloak_tdr_client_secret_name                = "/${local.environment}/keycloak/client/secret"
  keycloak_tdr_draft_metadata_client_secret_name = "/${local.environment}/keycloak/draft_metadata_client/secret"
  keycloak_tdr_export_client_secret_name         = "/${local.environment}/keycloak/export_client/secret"
  keycloak_tdr_read_client_secret_name           = "/${local.environment}/keycloak/user_read_client/secret"
  keycloak_tdr_transfer_service_secret_name      = "/${local.environment}/keycloak/transfer_service_client/secret"
  keycloak_user_password_name                    = "/${local.environment}/keycloak/password"
  keycloak_admin_password_name                   = "/${local.environment}/keycloak/admin/password"
  keycloak_admin_user_name                       = "/${local.environment}/keycloak/admin/user"
  keycloak_realm_admin_client_secret_name        = "/${local.environment}/keycloak/realm_admin_client/secret"
  keycloak_configuration_properties_name         = "/${local.environment}/keycloak/configuration_properties"
  keycloak_user_admin_client_secret_name         = "/${local.environment}/keycloak/user_admin_client/secret"
  keycloak_govuk_notify_api_key_name             = "/${local.environment}/keycloak/govuk_notify/api_key"
  keycloak_govuk_notify_template_id_name         = "/${local.environment}/keycloak/govuk_notify/template_id"
  keycloak_reporting_client_secret_name          = "/${local.environment}/keycloak/reporting_client/secret"
  keycloak_rotate_secrets_client_secret_name     = "/${local.environment}/keycloak/rotate_secrets_client/secret"
  keycloak_db_url                                = "/${local.environment}/keycloak/instance/url"

  slack_bot_token_name             = "/${local.environment}/slack/bot"
  slack_bau_webhook                = "/${local.environment}/slack/bau/webhook"
  slack_transfers_webhook          = "/${local.environment}/slack/transfers/webhook"
  slack_admin_action_alert_webhook = "/${local.environment}/slack/admin_action_alert/webhook"
  tdr_reporting_slack_channel_id   = "/${local.environment}/slack/tdr_reporting/channel_id"

  keycloak_reporting_client_id      = "tdr-reporting"
  keycloak_backend-checks_client_id = "tdr-backend-checks"
  keycloak_draft-metadata_client_id = "tdr-draft-metadata"
  keycloak_export_client_id         = "tdr-export"
  keycloak_user_read_client_id      = "tdr-user-read"

  //Set to true to create security audit IAM user group
  security_audit = false

  file_upload_data_function_name        = "${var.project}-file-upload-data-${local.environment}"
  api_update_v2_function_name           = "${var.project}-api-update-v2-${local.environment}"
  backend_checks_results_function_name  = "${var.project}-backend-checks-results-${local.environment}"
  redacted_files_function_name          = "${var.project}-redacted-files-${local.environment}"
  statuses_function_name                = "${var.project}-statuses-${local.environment}"
  inactive_keycloak_users_function_name = "${var.project}-inactive-keycloak-users-${local.environment}"
  file_checks_function_name             = "${var.project}-file-checks-${local.environment}"
  file_checks_lambda_role_arn           = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${local.file_checks_function_name}-role"

  runtime_python_3_13 = "python3.13"

  url_path      = "/${local.environment}/consignmentapi/instance/url"
  tmp_directory = "/tmp"

  //tre has used different naming conventions for its environment names
  tre_environment     = local.environment == "intg" ? "int" : local.environment
  tre_export_role_arn = module.tre_configuration.terraform_config[local.tre_environment]["s3_export_bucket_reader_arn"]

  talend_export_role_arn = module.talend_configuration.terraform_config[local.environment == "dev" ? "intg" : local.environment]["remote_engine_instance_profile_role"]

  dr2_copy_files_role = module.dr2_configuration.terraform_config[local.environment == "dev" ? "intg" : local.environment]["tdr_importer_role"]

  standard_export_bucket_read_access_roles = compact(concat([local.talend_export_role_arn], [local.e2e_testing_role_arn]))
  judgment_export_bucket_read_access_roles = [local.tre_export_role_arn]

  // s3 internal bucket encryption
  internal_s3_encryption_key_arn = module.s3_internal_kms_key.kms_key_arn
  internal_bucket_key_enabled    = true

  // s3 upload bucket encryption
  upload_dirty_s3_encryption_key_arn = module.s3_upload_kms_key.kms_key_arn
  upload_dirty_bucket_key_enabled    = true
  // event bus hosted on tre environments
  da_event_bus_arn     = module.tre_configuration.terraform_config[local.tre_environment]["da_eventbus"]
  da_event_bus_kms_key = module.tre_configuration.terraform_config["${local.tre_environment}_da_eventbus_kms_arn"]

  da_reference_generator_url   = module.tdr_configuration.terraform_config["reference_generator_${local.environment}_url"]
  da_reference_generator_limit = module.tdr_configuration.terraform_config["reference_generator_limit"]

  //feature access blocks
  block_shared_keycloak_pages      = local.environment == "intg" ? false : true
  block_skip_metadata_review       = local.environment == "prod" ? true : false
  block_file_checks_failure_v2     = false
  block_connector_sharepoint_pages = false
  block_add_context_tagging        = local.environment == "prod" ? true : false

  disable_users_dry_run          = false
  draft_metadata_s3_bucket_name  = "${var.project}-draft-metadata-${local.environment}"
  transfer_errors_s3_bucket_name = "${var.project}-transfer-errors-${local.environment}"

  flat_format_bucket_name          = "tdr-export-${local.environment}"
  flat_format_judgment_bucket_name = "tdr-export-judgment-${local.environment}"

  upload_files_cloudfront_dirty_bucket_name = "${var.project}-upload-files-cloudfront-dirty-${local.environment}"
  upload_files_quarantine_bucket_name       = "${var.project}-upload-files-quarantine-${local.environment}"
  upload_files_bucket_name                  = "${var.project}-upload-files-${local.environment}"

  account_regional_suffix = "-${data.aws_caller_identity.current.account_id}-${data.aws_region.current.region}-an"

  namespaced_upload_files_cloudfront_dirty_bucket_name = var.create_account_regional_buckets ? "${local.upload_files_cloudfront_dirty_bucket_name}${local.account_regional_suffix}" : local.upload_files_cloudfront_dirty_bucket_name
  namespaced_upload_files_quarantine_bucket_name       = var.create_account_regional_buckets ? "${local.upload_files_quarantine_bucket_name}${local.account_regional_suffix}" : local.upload_files_quarantine_bucket_name
  namespaced_upload_files_bucket_name                  = var.create_account_regional_buckets ? "${local.upload_files_bucket_name}${local.account_regional_suffix}" : local.upload_files_bucket_name

  namespaced_flat_format_bucket_name          = var.create_account_regional_buckets ? "${local.flat_format_bucket_name}${local.account_regional_suffix}" : local.flat_format_bucket_name
  namespaced_flat_format_judgment_bucket_name = var.create_account_regional_buckets ? "${local.flat_format_judgment_bucket_name}${local.account_regional_suffix}" : local.flat_format_judgment_bucket_name

  athena_results_bucket_name = "tdr-athena-results-${local.environment}"

  aws_guardduty_ecr_arn = module.tdr_configuration.terraform_config["aws_guardduty_ecr_arn"]

  rds_retention_period_days = local.environment == "prod" ? 30 : 7

  aws_logs_delivery_account_id = module.tdr_configuration.terraform_config["aws_logs_delivery_account_id"]

  # AYR
  ayr_terraform_deployer_roles = {
    dev = [
      format(
        "arn:aws:iam::%s:role/%s",
        module.ayr_configuration.account_numbers["non_prod"],
        "terraform-application-deployer"
      )
    ]

    intg = [
      format(
        "arn:aws:iam::%s:role/%s",
        module.ayr_configuration.account_numbers["non_prod"],
        "terraform-application-deployer"
      )
    ]

    staging = [
      format(
        "arn:aws:iam::%s:role/%s",
        module.ayr_configuration.account_numbers["non_prod"],
        "terraform-application-deployer"
      ),
      format(
        "arn:aws:iam::%s:role/%s",
        module.ayr_configuration.account_numbers["prod"],
        "terraform-application-deployer"
      )
    ]

    prod = [
      format(
        "arn:aws:iam::%s:role/%s",
        module.ayr_configuration.account_numbers["prod"],
        "terraform-application-deployer"
      )
    ]
  }

  enable_wiz_sensor = false

  s3_put_request_header_acl_parameter           = "/${local.environment}/s3_put_request/header/acl"
  s3_put_request_header_if_none_match_parameter = "/${local.environment}/s3_put_request/header/if_none_match"

  waf_alb_target_groups = [module.keycloak_tdr_alb.alb_arn, module.consignment_api_alb.alb_arn, module.frontend_alb.alb_arn, module.transfer_service_tdr_alb[0].alb_arn]

  athena_metadata_checks_database_name = "athena-tdr-metadata-checks-${local.environment}"

  metadata_version_override = local.environment == "prod" ? "" : "TDRD-1891-"

  block_mock_series_ingest = local.environment == "intg" ? false : true
}
