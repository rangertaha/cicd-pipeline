# AWS Jenkins Module

![Architecture](./architecture.png)

Runs Jenkins on an EC2 instance with an Elastic IP. cloud-init installs Jenkins and Java 21 on Ubuntu 24.04 LTS. The root volume is encrypted, IMDSv2 is required, and SSH and port 8080 are only open to the CIDR blocks given.

The module doesn't configure the AWS provider; set it up in the calling configuration, as `examples/aws` does.

## Usage

```hcl
module "jenkins" {
  source = "github.com/rangertaha/cicd-pipeline//modules/aws/jenkins"

  public_key        = file("~/.ssh/id_ed25519.pub")
  allowed_ssh_cidrs = ["203.0.113.10/32"]
  allowed_web_cidrs = ["203.0.113.10/32"]
}
```

## Inputs

| Name | Description | Default |
|---|---|---|
| `public_key` | SSH public key for the `ubuntu` user | required |
| `allowed_ssh_cidrs` | CIDR blocks allowed to SSH in | required |
| `allowed_web_cidrs` | CIDR blocks allowed to reach port 8080 | required |
| `name` | Name for the instance, key pair and security group | `jenkins` |
| `release` | Version tag on every resource | `1.0.0` |
| `instance_type` | EC2 instance type | `t3.small` |
| `volume_size` | Root volume size in GB | `30` |
| `subnet_id` | Subnet to launch in | default VPC |
| `ami_id` | AMI to use; later changes are ignored | latest Ubuntu 24.04 |
| `tags` | Extra tags | `{}` |

## Outputs

| Name | Description |
|---|---|
| `public_ip` | Elastic IP |
| `jenkins_url` | `http://<ip>:8080` |
| `instance_id` | EC2 instance id |
| `security_group_id` | Security group id |
