{
  "Statement": [
    {
      "Sid": "KMSs3DraftMetadataBucketPermission",
      "Action": [
        "kms:Decrypt",
        "kms:GenerateDataKey"
      ],
      "Effect": "Allow",
      "Resource": ${kms_bucket_key_arns}
    },
    {
      "Action": [
        "S3:GetObject",
        "s3:GetObjectTagging",
        "s3:PutObject",
        "s3:PutObjectTagging"
      ],
      "Effect": "Allow",
      "Resource": [
        "arn:aws:s3:::${draft_metadata_bucket_name}/*",
        "arn:aws:s3:::${draft_metadata_bucket_name}"
      ]
    },
    {
      "Sid": "S3TransferErrorsBucketPermission",
      "Action": [
        "s3:GetObject",
        "s3:GetObjectTagging",
        "s3:ListBucket"
      ],
      "Effect": "Allow",
      "Resource": [
        "arn:aws:s3:::${transfer_errors_bucket_name}",
        "arn:aws:s3:::${transfer_errors_bucket_name}/*"
      ]
    }
  ],
  "Version": "2012-10-17"
}
