locals {
  # Abbreviated names keep account-regional bucket names, including "-logs"
  # buckets, within the 63 character limit after the account and region
  # suffix is added. Global names must stay unchanged for existing buckets.
  bucket_function_names = {
    upload_files_cloudfront_dirty = {
      global           = "upload-files-cloudfront-dirty"
      account_regional = "upload-cf-dirty"
    }
    upload_files_quarantine = {
      global           = "upload-files-quarantine"
      account_regional = "upload-quarantine"
    }
    consignment_export_judgment = {
      global           = "consignment-export-judgment"
      account_regional = "bagit-exp-judgment"
    }
    create_bulk_keycloak_users = {
      global           = "create-bulk-keycloak-users"
      account_regional = "bulk-keycloak-users"
    }
    shield_team_information = {
      global           = "shield-team-information"
      account_regional = "shield-team-info"
    }
    athena_metadata_checks = {
      global           = "athena-tdr-metadata-checks"
      account_regional = "athena-tdr-md-checks"
    }
  }

  bucket_functions = {
    for key, names in local.bucket_function_names :
    key => var.create_account_regional_buckets ? names.account_regional : names.global
  }

  athena_metadata_checks_bucket_name = "${local.bucket_functions.athena_metadata_checks}-${local.environment}"
}
