locals {
  tags = merge(var.tags, {
    Name    = "${var.name}-${var.release}"
    Version = var.release
  })
}

data "aws_ssm_parameter" "ubuntu" {
  count = var.ami_id == null ? 1 : 0
  name  = "/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

data "aws_subnet" "selected" {
  count = var.subnet_id == null ? 0 : 1
  id    = var.subnet_id
}

resource "aws_key_pair" "jenkins" {
  key_name_prefix = "${var.name}-"
  public_key      = var.public_key
  tags            = local.tags
}

resource "aws_security_group" "jenkins" {
  name_prefix = "${var.name}-"
  description = "SSH and Jenkins web access"
  vpc_id      = var.subnet_id == null ? null : data.aws_subnet.selected[0].vpc_id
  tags        = local.tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  for_each          = toset(var.allowed_ssh_cidrs)
  security_group_id = aws_security_group.jenkins.id
  description       = "SSH"
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = each.value
  tags              = local.tags
}

resource "aws_vpc_security_group_ingress_rule" "web" {
  for_each          = toset(var.allowed_web_cidrs)
  security_group_id = aws_security_group.jenkins.id
  description       = "Jenkins"
  ip_protocol       = "tcp"
  from_port         = 8080
  to_port           = 8080
  cidr_ipv4         = each.value
  tags              = local.tags
}

resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.jenkins.id
  description       = "All outbound"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
  tags              = local.tags
}

resource "aws_instance" "jenkins" {
  ami                    = coalesce(var.ami_id, one(data.aws_ssm_parameter.ubuntu[*].insecure_value))
  instance_type          = var.instance_type
  key_name               = aws_key_pair.jenkins.key_name
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [aws_security_group.jenkins.id]
  user_data              = file("${path.module}/cloud-init.yaml")
  tags                   = local.tags
  volume_tags            = local.tags

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = var.volume_size
    encrypted   = true
  }

  lifecycle {
    ignore_changes = [ami]
  }
}

resource "aws_eip" "jenkins" {
  domain   = "vpc"
  instance = aws_instance.jenkins.id
  tags     = local.tags
}
