locals {
  //Apply only to INTG/STAGING
  event_handling_count                        = contains(["dev", "prod"], local.environment) ? 0 : 1
  sqs_name                                    = "tdr-external-event-handling-sqs-${local.environment}"
  external_event_handler_function_name        = "tdr-external-events-handler-${local.environment}"
  dr2_ingest_topic_arn                        = try(module.dr2_configuration.terraform_config[local.environment]["notifications_sns_topic_arn"], null)
  external_event_handling_lambda_timeout_secs = 60
  allow_file_status_update                    = local.environment == "prod" ? "false" : "true"
  default_debug_mode                          = false
  sns_message_type_ingest_complete            = "preserve.digital.asset.ingest.complete"
}

module "external_event_handling_sqs_queue" {
  count      = local.event_handling_count
  source     = "./da-terraform-modules/sqs"
  tags       = local.common_tags
  queue_name = local.sqs_name
  sqs_policy = templatefile("./templates/sqs/external_event_handling_policy.json.tpl", {
    region               = local.region,
    environment          = local.environment,
    account_id           = data.aws_caller_identity.current.account_id,
    sqs_name             = local.sqs_name,
    dr2_ingest_topic_arn = local.dr2_ingest_topic_arn
  })
  encryption_type    = "sse"
  visibility_timeout = 6 * local.external_event_handling_lambda_timeout_secs
}

resource "aws_sns_topic_subscription" "dr2_ingest" {
  count                = local.dr2_ingest_topic_arn != null ? 1 : 0
  endpoint             = "arn:aws:sqs:eu-west-2:${var.tdr_account_number}:${local.sqs_name}"
  protocol             = "sqs"
  topic_arn            = local.dr2_ingest_topic_arn
  raw_message_delivery = true
  filter_policy        = templatefile("./templates/sns/dr2_ingest_filter_policy.json.tpl", { sns_message_type_ingest_complete = local.sns_message_type_ingest_complete })
  filter_policy_scope  = "MessageBody"
}

module "external_event_handler_lambda" {
  count         = local.event_handling_count
  source        = "./da-terraform-modules/lambda"
  function_name = local.external_event_handler_function_name
  tags          = local.common_tags
  handler       = "uk.gov.nationalarchives.externalevent.Lambda::handleRequest"
  lambda_sqs_queue_mappings = [{
    sqs_queue_arn         = "arn:aws:sqs:eu-west-2:${var.tdr_account_number}:${local.sqs_name}",
    ignore_enabled_status = false
  }]
  timeout_seconds      = local.external_event_handling_lambda_timeout_secs
  reserved_concurrency = 10
  memory_size          = 512
  runtime              = "java${module.global_parameters.lambda_java_runtimes["external-event-handling"]}"
  policies = {
    "TDRExternalEventHandlerLambdaPolicy${title(local.environment)}" = templatefile("./templates/iam_policy/external_event_handler_lambda_policy.json.tpl", {
      function_name          = local.external_event_handler_function_name
      account_id             = var.tdr_account_number
      kms_key_id             = module.encryption_key.kms_key_arn
      sqs_queue              = local.sqs_name,
      export_bucket          = module.flat_format_export_bucket.s3_bucket_name
      judgment_export_bucket = module.flat_format_export_bucket_judgment.s3_bucket_name
      parameter_name         = local.keycloak_backend_checks_secret_name
      dirty_bucket           = module.upload_file_cloudfront_dirty_s3.s3_bucket_name
      clean_bucket           = module.upload_bucket.s3_bucket_name
      quarantine_bucket      = module.upload_bucket_quarantine.s3_bucket_name
    })
  }
  plaintext_env_vars = {
    EXPORT_BUCKET                    = module.flat_format_export_bucket.s3_bucket_name,
    JUDGMENT_EXPORT_BUCKET           = module.flat_format_export_bucket_judgment.s3_bucket_name,
    DR2_INGEST_TAG_KEY               = local.object_tag_dr2_ingest_key,
    DR2_INGEST_TAG_VALUE             = local.object_tag_dr2_ingest_value_complete,
    DIRTY_BUCKET                     = module.upload_file_cloudfront_dirty_s3.s3_bucket_name,
    CLEAN_BUCKET                     = module.upload_bucket.s3_bucket_name,
    QUARANTINE_BUCKET                = module.upload_bucket_quarantine.s3_bucket_name,
    CONSIGNMENT_ID_TAG               = "ConsignmentId",
    USER_ID_TAG                      = "UserId",
    ASSET_SOURCE_TAG                 = "AssetSource",
    UPLOAD_MATCH_ID_TAG              = "UploadMatchId",
    API_URL                          = "${module.consignment_api.api_url}/graphql",
    AUTH_URL                         = local.keycloak_auth_url
    CLIENT_ID                        = local.keycloak_backend-checks_client_id
    CLIENT_SECRET_PATH               = local.keycloak_backend_checks_secret_name
    ALLOW_FILE_STATUS_UPDATE         = local.allow_file_status_update
    DEBUG_INCOMING_MESSAGE           = local.default_debug_mode
    SNS_MESSAGE_TYPE_INGEST_COMPLETE = local.sns_message_type_ingest_complete
  }
}
