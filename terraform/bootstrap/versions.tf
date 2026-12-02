terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "eu-west-3"


  # Tags
  default_tags {
    tags = {
      "Project"   = "aws-devops-platform"
      "ManagedBy" = "terraform"
    }
  }
}
