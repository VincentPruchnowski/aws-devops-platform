# AWS account ID
data "aws_caller_identity" "current" {}

# The bucket, name is unique and we add account ID to make it unique across all AWS accounts
resource "aws_s3_bucket" "tfstate" {
  bucket = "aws-devops-platform-tfstate-${data.aws_caller_identity.current.account_id}"

  # Protection: Terraform will refuse to delete this bucket
  lifecycle {
    prevent_destroy = true
  }
}

# Keep every version of the state file, so we can roll back to any previous version if needed
resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id
  versioning_configuration {
    status = "Enabled"
  }
}

# Encrypt the files at rest
resource "aws_s3_bucket_server_side_encryption_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Block any public access to the bucket
resource "aws_s3_bucket_public_access_block" "tfstate" {
  bucket                  = aws_s3_bucket.tfstate.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

