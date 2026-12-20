mock_provider "aws" {
  override_data {
    target = data.aws_ssm_parameter.ubuntu
    values = {
      insecure_value = "ami-0ubuntu2404"
    }
  }

  override_data {
    target = data.aws_subnet.selected
    values = {
      vpc_id = "vpc-0abc"
    }
  }
}

variables {
  public_key        = "ssh-ed25519 AAAATEST test"
  allowed_ssh_cidrs = ["203.0.113.10/32"]
  allowed_web_cidrs = ["203.0.113.0/24", "198.51.100.0/24"]
}

run "custom_ami_and_subnet" {
  command = apply

  variables {
    ami_id    = "ami-0custom"
    subnet_id = "subnet-0abc"
    tags      = { Team = "ci" }
  }

  assert {
    condition     = aws_instance.jenkins.ami == "ami-0custom"
    error_message = "ami_id should win over the SSM lookup"
  }

  assert {
    condition     = length(data.aws_ssm_parameter.ubuntu) == 0
    error_message = "the SSM lookup should be skipped when ami_id is set"
  }

  assert {
    condition     = aws_security_group.jenkins.vpc_id == "vpc-0abc"
    error_message = "the security group should be in the subnet's VPC"
  }

  assert {
    condition     = aws_instance.jenkins.tags["Team"] == "ci" && aws_instance.jenkins.tags["Name"] == "jenkins-1.0.0"
    error_message = "extra tags should be merged with Name and Version"
  }
}
