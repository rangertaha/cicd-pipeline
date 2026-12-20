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

run "defaults" {
  command = apply

  assert {
    condition     = aws_instance.jenkins.ami == "ami-0ubuntu2404"
    error_message = "should use the Ubuntu 24.04 AMI from SSM"
  }

  assert {
    condition     = aws_instance.jenkins.metadata_options[0].http_tokens == "required"
    error_message = "IMDSv2 should be required"
  }

  assert {
    condition     = aws_instance.jenkins.root_block_device[0].encrypted && aws_instance.jenkins.root_block_device[0].volume_type == "gp3"
    error_message = "root volume should be encrypted gp3"
  }

  assert {
    condition     = strcontains(aws_instance.jenkins.user_data, "jenkins.io-2026.key") && strcontains(aws_instance.jenkins.user_data, "openjdk-21")
    error_message = "cloud-init should install Jenkins with Java 21 and the current key"
  }

  assert {
    condition     = length(aws_vpc_security_group_ingress_rule.ssh) == 1 && aws_vpc_security_group_ingress_rule.ssh["203.0.113.10/32"].from_port == 22
    error_message = "SSH should be open only to allowed_ssh_cidrs"
  }

  assert {
    condition     = toset(keys(aws_vpc_security_group_ingress_rule.web)) == toset(["203.0.113.0/24", "198.51.100.0/24"])
    error_message = "8080 should be open only to allowed_web_cidrs"
  }

  assert {
    condition     = alltrue([for r in aws_vpc_security_group_ingress_rule.web : r.from_port == 8080 && r.to_port == 8080])
    error_message = "the web rule should be port 8080"
  }

  assert {
    condition     = aws_eip.jenkins.domain == "vpc"
    error_message = "EIP should be in the VPC domain"
  }

  assert {
    condition     = length(data.aws_subnet.selected) == 0
    error_message = "without a subnet the default VPC should be used"
  }
}

run "invalid_cidr_is_rejected" {
  command = plan

  variables {
    allowed_ssh_cidrs = ["not-a-cidr"]
  }

  expect_failures = [var.allowed_ssh_cidrs]
}

run "ipv6_cidr_is_rejected" {
  command = plan

  variables {
    allowed_web_cidrs = ["2001:db8::/32"]
  }

  expect_failures = [var.allowed_web_cidrs]
}

run "host_bits_are_rejected" {
  command = plan

  variables {
    allowed_ssh_cidrs = ["10.0.0.5/24"]
  }

  expect_failures = [var.allowed_ssh_cidrs]
}

run "empty_ami_is_rejected" {
  command = plan

  variables {
    ami_id = ""
  }

  expect_failures = [var.ami_id]
}
