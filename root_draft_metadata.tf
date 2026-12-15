locals {
  retry_check_scan_result_delay_seconds = 5
}

module "draft_metadata_persistence_lambda" {
  source          = "./da-terraform-modules/lambda"
  function_name   = "tdr-draft-metadata-persistence-${local.environment}"
  handler         = "uk.gov.nationalarchives.tdr.draftmetadatapersistence.Lambda::handleRequest"
  runtime         = "java${module.global_parameters.lambda_java_runtimes["draft-metadata-validator"]}"
  tags            = local.common_tags
  timeout_seconds = 240
  memory_size     = 1024
  policies = {
    "TDRDraftMetadataPersistenceLambdaPolicy${title(local.environment)}" = templatefile("./templates/iam_policy/draft_metadata_persistence_lambda.json.tpl", {
      account_id     = var.tdr_account_number
      environment    = local.environment
      parameter_name = local.keycloak_tdr_draft_metadata_client_secret_name
      bucket_name    = module.draft_metadata_bucket.s3_bucket_name
      kms_key_arn    = module.s3_internal_kms_key.kms_key_arn
    })
  }
  plaintext_env_vars = merge({
    API_URL                      = "${module.consignment_api.api_url}/graphql"
    AUTH_URL                     = local.keycloak_auth_url
    CLIENT_SECRET_PATH           = local.keycloak_tdr_draft_metadata_client_secret_name
    BUCKET_NAME                  = module.draft_metadata_bucket.s3_bucket_name
    BATCH_SIZE_FOR_METADATA      = 400
    MAX_CONCURRENCY_FOR_METADATA = 10
  }, local.metadata_version_override != "" ? { METADATA_VERSION_OVERRIDE = local.metadata_version_override } : {})
}

module "draft_metadata_checks_lambda" {
  source          = "./da-terraform-modules/lambda"
  function_name   = "tdr-draft-metadata-checks-${local.environment}"
  handler         = "uk.gov.nationalarchives.tdr.draftmetadatachecks.Lambda::handleRequest"
  runtime         = "java${module.global_parameters.lambda_java_runtimes["draft-metadata-validator"]}"
  tags            = local.common_tags
  timeout_seconds = 900
  memory_size     = 2048
  policies = {
    "TDRDraftMetadataValidationLambdaPolicy${title(local.environment)}" = templatefile("./templates/iam_policy/draft_metadata_checks_lambda.json.tpl", {
      account_id     = var.tdr_account_number
      environment    = local.environment
      parameter_name = local.keycloak_tdr_draft_metadata_client_secret_name
      bucket_name    = module.draft_metadata_bucket.s3_bucket_name
      kms_key_arn    = module.s3_internal_kms_key.kms_key_arn
    })
  }
  plaintext_env_vars = merge(
    {
      API_URL            = "${module.consignment_api.api_url}/graphql"
      AUTH_URL           = local.keycloak_auth_url
      CLIENT_SECRET_PATH = local.keycloak_tdr_draft_metadata_client_secret_name
      BUCKET_NAME        = module.draft_metadata_bucket.s3_bucket_name
    },
    local.metadata_version_override != "" ? { METADATA_VERSION_OVERRIDE = local.metadata_version_override } : {}
  )
}

module "draft_metadata_bucket" {
  source                          = "./da-terraform-modules/s3"
  bucket_name                     = local.draft_metadata_s3_bucket_name
  common_tags                     = local.common_tags
  kms_key_arn                     = module.s3_internal_kms_key.kms_key_arn
  log_bucket_lifecycle_rules      = local.bucket_logs_lifecycle_rules
  enable_log_bucket_lifecycle     = true
  create_account_regional_buckets = var.create_account_regional_buckets
}

data "aws_ssm_parameter" "draft_metadata_keycloak_secret" {
  name            = local.keycloak_tdr_draft_metadata_client_secret_name
  with_decryption = true
  depends_on      = [module.keycloak_ssm_parameters]
}

resource "aws_cloudwatch_event_connection" "consignment_api_connection" {
  name               = "TDRConsignmentAPIConnection${title(local.environment)}"
  authorization_type = "OAUTH_CLIENT_CREDENTIALS"

  auth_parameters {
    oauth {
      client_parameters {
        client_id     = local.keycloak_draft-metadata_client_id
        client_secret = data.aws_ssm_parameter.draft_metadata_keycloak_secret.value
      }

      authorization_endpoint = "${local.keycloak_auth_url}/realms/tdr/protocol/openid-connect/token"
      http_method            = "POST"

      oauth_http_parameters {
        body {
          key             = "grant_type"
          value           = "client_credentials"
          is_value_secret = false
        }
      }
    }
  }
}

resource "aws_iam_policy" "draft_metadata_checks_policy" {
  name        = "TDRMetadataChecksPolicy${title(local.environment)}"
  description = "Policy to allow necessary lambda executions from step function and s3 access"

  policy = templatefile("./templates/iam_policy/metadata_checks_policy.json.tpl", {
    resources = jsonencode([
      module.draft_metadata_checks_lambda.lambda_arn,
      module.draft_metadata_persistence_lambda.lambda_arn
    ]),
    draft_metadata_bucket = module.draft_metadata_bucket.s3_bucket_name
    quarantine_bucket     = module.upload_bucket_quarantine.s3_bucket_name
    s3_kms_key_arn        = module.s3_internal_kms_key.kms_key_arn
    sns_kms_key_arn       = module.encryption_key.kms_key_arn
    account_id            = data.aws_caller_identity.current.account_id
    environment           = local.environment
  })
}

resource "aws_iam_policy" "api_invoke_policy" {
  name = "TDRAPIInvokePolicy${title(local.environment)}"

  policy = templatefile("./templates/iam_policy/third_party_api_invocation_template.json.tpl", {
    region            = local.region
    account_number    = var.tdr_account_number
    connection_arn    = aws_cloudwatch_event_connection.consignment_api_connection.arn
    api_url           = module.consignment_api.api_url
    step_function_arn = module.draft_metadata_checks.step_function_arn
  })
}

module "draft_metadata_checks" {
  source             = "./da-terraform-modules/sfn"
  step_function_name = "TDRMetadataChecks${title(local.environment)}"
  step_function_definition = templatefile("./templates/step_function/metadata_checks_definition.json.tpl", {
    environment                    = local.environment
    consignment_api_url            = module.consignment_api.api_url,
    consignment_api_connection_arn = aws_cloudwatch_event_connection.consignment_api_connection.arn,
    checks_lambda_arn              = module.draft_metadata_checks_lambda.lambda_arn,
    persistence_lambda_arn         = module.draft_metadata_persistence_lambda.lambda_arn,
    draft_metadata_bucket          = module.draft_metadata_bucket.s3_bucket_name
    wait_time_seconds              = local.retry_check_scan_result_delay_seconds
    quarantine_bucket              = module.upload_bucket_quarantine.s3_bucket_name
    scan_complete_tag_key          = local.scan_complete_tag_key
    threat_found_value             = local.scan_complete_threat_found_value
    threat_clear_value             = local.scan_complete_threat_clear_value
    threat_found_result            = local.threat_found_result
    account_id                     = data.aws_caller_identity.current.account_id
  })
  step_function_role_policy_attachments = {
    "lambda-policy" : aws_iam_policy.draft_metadata_checks_policy.arn,
    "api-invoke-policy" : aws_iam_policy.api_invoke_policy.arn
  }
}
