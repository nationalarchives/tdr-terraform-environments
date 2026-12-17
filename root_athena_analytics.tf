module "athena_metadata_checks_s3" {
  source                          = "./da-terraform-modules/s3"
  bucket_name                     = local.athena_metadata_checks_bucket_name
  kms_key_arn                     = module.s3_internal_kms_key.kms_key_arn
  common_tags                     = local.common_tags
  enable_log_bucket_lifecycle     = true
  log_bucket_lifecycle_rules      = local.bucket_logs_lifecycle_rules
  create_account_regional_buckets = var.create_account_regional_buckets
}

module "athena_reporting_results_s3" {
  source                          = "./da-terraform-modules/s3"
  bucket_name                     = local.athena_results_bucket_name
  common_tags                     = local.common_tags
  kms_key_arn                     = module.s3_internal_kms_key.kms_key_arn
  enable_log_bucket_lifecycle     = true
  log_bucket_lifecycle_rules      = local.bucket_logs_lifecycle_rules
  create_account_regional_buckets = var.create_account_regional_buckets
}

module "athena_reporting_analytics" {
  source             = "./da-terraform-modules/athena"
  name               = "tdr_reporting_analytics"
  result_bucket_name = module.athena_reporting_results_s3.s3_bucket_name
  create_table_queries = {
    metadata_validation_reports = templatefile("${path.module}/templates/athena/metadata_validation_reports.sql.tpl", {
      bucket_name = module.athena_metadata_checks_s3.s3_bucket_name
    })
  }
  common_tags = local.common_tags
  kms_key_arn = module.s3_internal_kms_key.kms_key_arn

  depends_on = [module.athena_reporting_results_s3]
}

data "aws_iam_policy_document" "athena_analytics_policy_document" {
  statement {
    actions = [
      "athena:GetWorkGroup",
      "athena:ListWorkGroups",
      "athena:GetDataCatalog",
      "athena:ListDataCatalogs",
      "athena:BatchGetNamedQuery",
      "athena:BatchGetQueryExecution"
    ]
    resources = [
      "*"
    ]
  }

  statement {
    actions = [
      "athena:StartQueryExecution",
      "athena:StopQueryExecution",
      "athena:GetQueryExecution",
      "athena:GetQueryResults",
      "athena:ListQueryExecutions",
      "athena:ListNamedQueries",
      "athena:CreateNamedQuery",
      "athena:DeleteNamedQuery"
    ]
    resources = [
      module.athena_reporting_analytics.workgroup_arn
    ]
  }

  statement {
    actions = [
      "s3:GetObject",
      "s3:ListBucket",
      "s3:GetBucketLocation"
    ]
    resources = [
      module.athena_metadata_checks_s3.s3_bucket_arn,
      "${module.athena_metadata_checks_s3.s3_bucket_arn}/*"
    ]
  }

  statement {
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:ListBucket",
      "s3:DeleteObject",
      "s3:GetBucketLocation"
    ]
    resources = [
      module.athena_reporting_results_s3.s3_bucket_arn,
      "${module.athena_reporting_results_s3.s3_bucket_arn}/*"
    ]
  }

  statement {
    actions = [
      "kms:Decrypt",
      "kms:GenerateDataKey",
      "kms:Encrypt",
      "kms:ReEncrypt*",
      "kms:DescribeKey"
    ]
    resources = [
      module.s3_internal_kms_key.kms_key_arn
    ]
  }

  statement {
    actions = [
      "glue:GetDatabase",
      "glue:GetDatabases",
      "glue:GetTable",
      "glue:GetTables",
      "glue:CreateTable",
      "glue:GetPartitions",
      "glue:GetPartition",
      "glue:BatchGetPartition"
    ]
    resources = [
      "arn:aws:glue:*:*:catalog",
      "arn:aws:glue:*:*:database/*",
      "arn:aws:glue:*:*:table/*/*"
    ]
  }
}

module "athena_analytics_policy" {
  source        = "./da-terraform-modules/iam_policy"
  name          = "AWSSSO_TDRAthenaAnalyticsPolicy"
  tags          = local.common_tags
  policy_string = data.aws_iam_policy_document.athena_analytics_policy_document.json
}
