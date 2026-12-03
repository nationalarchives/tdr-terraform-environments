[
  {
    "name": "transfer-service",
    "image": "${app_image}",
    "networkMode": "awsvpc",
    "secrets": [
      {
        "name": "TRANSFER_SERVICE_CLIENT_SECRET",
        "valueFrom": "${transfer_service_client_secret_path}"
      }
    ],
    "environment": [
       {
         "name": "AWS_REGION",
         "value": "${aws_region}"
       },
       {
         "name": "RECORDS_UPLOAD_BUCKET_ARN",
         "value": "${records_upload_bucket_arn}"
       },
       {
         "name": "RECORDS_UPLOAD_BUCKET_NAME",
         "value": "${records_upload_bucket_name}"
       },
       {
         "name": "METADATA_UPLOAD_BUCKET_ARN",
         "value": "${metadata_upload_bucket_arn}"
       },
       {
         "name": "METADATA_UPLOAD_BUCKET_NAME",
         "value": "${metadata_upload_bucket_name}"
       },
      {
        "name": "TRANSFER_ERROR_BUCKET_NAME",
        "value": "${transfer_error_bucket_name}"
      },
      {
        "name": "CONSIGNMENT_EXPORT_BUCKET_NAME",
        "value": "${consignment_export_bucket_name}"
      },
       {
         "name": "CONSIGNMENT_API_URL",
         "value": "${consignment_api_url}/graphql"
       },
       {
         "name": "AUTH_URL",
         "value": "${auth_url}"
       },
       {
         "name": "API_PORT",
         "value": "${transfer_service_api_port}"
       },
       {
        "name": "MAX_NUMBER_RECORDS",
        "value": "${max_number_records}"
       },
       {
         "name": "MAX_INDIVIDUAL_FILE_SIZE_MB",
         "value": "${max_individual_file_size_mb}"
       },
       {
         "name": "MAX_TRANSFER_SIZE_MB",
         "value": "${max_transfer_size_mb}"
       },
      {
        "name": "THROTTLE_AMOUNT",
        "value": "${throttle_amount}"
      },
      {
        "name": "THROTTLE_PER_MS",
        "value": "${throttle_per_ms}"
      },
      {
        "name": "USER_EMAIL_SNS_TOPIC_ARN",
        "value": "${user_email_sns_topic_arn}"
      },
      {
        "name": "USER_READ_CLIENT_ID",
        "value": "${user_read_client_id}"
      },
      {
        "name": "USER_READ_CLIENT_SECRET",
        "value": "${user_read_client_secret}"
      },
      {
        "name": "AGGREGATE_PROCESSING_QUEUE_URL",
        "value": "${aggregate_processing_queue_url}"
      },
      {
        "name": "EXTERNAL_EVENT_HANDLING_QUEUE_URL",
        "value": "${external_event_handling_queue_url}"
      },
      {
        "name": "S3_ACL_HEADER_VALUE",
        "value": "${s3_acl_header_value}"
      },
      {
        "name": "S3_IF_NONE_MATCH_HEADER_VALUE",
        "value": "${s3_if_none_match_header_value}"
      },
      {
        "name": "BLOCK_API_DOCUMENTATION",
        "value": "${block_api_documentation}"
      },
      {
        "name": "BLOCK_SERVICE_ENDPOINTS",
        "value": "${block_service_endpoints}"
      },
      {
        "name": "BLOCK_INGEST_COMPLETE",
        "value": "${block_ingest_complete}"
      },
      {
        "name": "BLOCK_TDR_CUSTOM_TAGS",
        "value": "${block_tdr_custom_tags}"
      },
      {
        "name": "DR2_INGEST_TAG_KEY",
        "value": "${dr2_ingest_tag_key}"
      },
      {
        "name": "DR2_INGEST_TAG_VALUE",
        "value": "${dr2_ingest_tag_value}"
      },
      {
        "name": "LOG_HEADERS",
        "value": "${log_headers}"
      },
      {
        "name": "LOG_BODY",
        "value": "${log_body}"
      },
      {
        "name": "IGNORE_SITE_NAME_BODIES",
        "value": "${ignore_site_name_bodies}"
      },
      {
        "name": "OVERRIDE_INCLUDE_TOP_LEVEL_FOLDER",
        "value": "${override_include_top_level_folder}"
      },
      {
        "name": "MAX_CONSIGNMENTS_WITHOUT_SERIES",
        "value": "${max_consignments_without_series}"
      },
      {
        "name": "ERROR_TRANSFERS_WITHOUT_SERIES",
        "value": "${error_pattern_transfers_without_series}"
      },
      {
        "name": "ERROR_INCORRECT_UPLOAD_STATE",
        "value": "${error_pattern_incorrect_upload_state}"
      },
      {
        "name": "ERROR_CONSIGNMENT_ACCESS_DENIED",
        "value": "${error_pattern_consignment_access_denied}"
      },
      {
        "name": "FEATURE_ACCESS_CONTROL_SHAREPOINT_UPLOAD",
        "value": "${feature_access_control_sharepoint_upload}"
      },
      {
        "name": "FEATURE_ACCESS_CONTROL_TRANSFER_ERRORS",
        "value": "${feature_access_control_transfer_errors}"
      },
      {
        "name": "ERROR_TRANSFER_FUNCTION_ACCESS_DENIED",
        "value": "${error_pattern_transfer_function_access_denied}"
      }
    ],
    "logConfiguration": {
      "logDriver": "awslogs",
      "options": {
        "awslogs-group": "${log_group_name}",
        "awslogs-region": "${aws_region}",
        "awslogs-stream-prefix": "ecs"
      }
    },
    "portMappings": [
      {
        "containerPort": 8080,
        "hostPort": 8080
      }
    ]
  }
]
