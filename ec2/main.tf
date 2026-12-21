terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

locals {
  name_prefix = "tf-practice-${var.environment}"
  common_tags = {
    Project     = "tf-playground"
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_instance" "practice" {
  count         = var.instance_count
  ami           = data.aws_ssm_parameter.al2023.value
  instance_type = var.instance_type

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-${count.index + 1}"
  })
}
