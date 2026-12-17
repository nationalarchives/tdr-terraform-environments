{
  "Statement": [
    {
      "Sid": "KMSs3ExportBucketPermission",
      "Action": [
        "kms:Decrypt",
        "kms:GenerateDataKey"
      ],
      "Effect": "Allow",
      "Resource": ${kms_bucket_key_arns}
    },
    {
      "Sid": "ReadS3ExportBucketsPermission",
      "Action": [
        "s3:GetObject",
        "s3:ListBucket"
      ],
      "Effect": "Allow",
      "Resource": [
        "arn:aws:s3:::${consignment_export_bucket_name}/*",
        "arn:aws:s3:::${consignment_export_bucket_name}",
        "arn:aws:s3:::${export_bucket_name}/*",
        "arn:aws:s3:::${export_bucket_name}"
      ]
    }
  ],
  "Version": "2012-10-17"
}
