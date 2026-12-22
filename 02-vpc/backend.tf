terraform {
  backend "s3" {
    bucket         = "tf-state-854113833587"
    key            = "02-vpc/terraform.tfstate"
    region         = "ap-southeast-1"
    dynamodb_table = "tf-state-lock"
    encrypt        = true
  }
}