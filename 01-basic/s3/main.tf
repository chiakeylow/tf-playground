terraform {


  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-southeast-1"
}

variable "bucket_purposes" {
  type    = set(string)
  default = ["logs", "backups"]
}

data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "practice" {
  for_each = var.bucket_purposes
  bucket   = "tf-practice-${each.key}-${data.aws_caller_identity.current.account_id}"

  tags = {
    Purpose = each.key
  }
}

output "bucket_names" {
  value = { for k, b in aws_s3_bucket.practice : k => b.bucket }
}
