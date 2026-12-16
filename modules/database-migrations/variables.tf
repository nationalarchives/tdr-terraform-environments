variable "environment" {}
variable "vpc_id" {}
variable "common_tags" {}
variable "private_subnets" {}
variable "db_url" {}
variable "db_instance_id" {}
variable "runtime" {
  description = "Java runtime versions used by Lambda functions"
  type        = string
}
variable "bucket_name" {
  description = "Database migrations bucket name"
  type        = string
}
