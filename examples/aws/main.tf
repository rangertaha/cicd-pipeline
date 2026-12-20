terraform {
  required_version = ">= 1.7"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region
}

module "jenkins" {
  source = "../../modules/aws/jenkins"

  public_key        = file(pathexpand(var.public_key_path))
  allowed_ssh_cidrs = var.allowed_cidrs
  allowed_web_cidrs = var.allowed_cidrs
}
