output "tfstate_bucket_name" {
  description = "S3 bucket that store the Terraform state"
  value       = aws_s3_bucket.tfstate.bucket
}
