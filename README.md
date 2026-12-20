# Basic CI/CD Pipeline

[![CI](https://github.com/rangertaha/cicd-pipeline/actions/workflows/ci.yml/badge.svg)](https://github.com/rangertaha/cicd-pipeline/actions/workflows/ci.yml)
[![Terraform 1.7+](https://img.shields.io/badge/terraform-1.7%2B-7B42BC.svg)](https://developer.hashicorp.com/terraform)
[![License](https://img.shields.io/github/license/rangertaha/cicd-pipeline)](LICENSE)

EC2 based CI/CD Pipeline Terraform module. It runs a Jenkins server on an EC2 instance with an Elastic IP.

![Architecture](docs/architecture.png)

The instance runs Ubuntu 24.04 LTS, and cloud-init installs Jenkins from the Jenkins apt repo with Java 21. SSH and the Jenkins port (8080) are only open to the CIDR blocks you give it.

## Requirements

* [Terraform](https://developer.hashicorp.com/terraform/install) 1.7 or newer
* [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2.html), configured with `aws configure`
* An SSH key pair, `~/.ssh/id_ed25519` by default

## Deploy

Change to the example folder and copy the example variables:

```bash
cd examples/aws/
cp terraform.tfvars.example terraform.tfvars
```

Set `allowed_cidrs` in `terraform.tfvars` to your own address, such as `["203.0.113.10/32"]`. Then:

```bash
terraform init
terraform plan
terraform apply
```

## Browser Access

Jenkins takes a few minutes to install after the apply. Then open the URL from:

```bash
terraform output -raw jenkins_url
```

![Jenkins](docs/results.png)

## Unlock Jenkins

To unlock Jenkins the first time you need the initial admin password:

```bash
ssh ubuntu@$(terraform output -raw public_ip) 'sudo cat /var/lib/jenkins/secrets/initialAdminPassword'
```

## Login/SSH

```bash
ssh ubuntu@$(terraform output -raw public_ip)
```

## Destroy

To remove the server and all associated resources:

```bash
terraform destroy
```

## Customizations

The module's inputs and outputs are listed in [modules/aws/jenkins](modules/aws/jenkins/README.md). The example passes `region`, `public_key_path` and `allowed_cidrs`; add more in `examples/aws/main.tf`.

## Tests

The module has `terraform test` tests that use a mocked AWS provider, so they need no AWS account:

```bash
cd modules/aws/jenkins
terraform init -backend=false
terraform test
```

## TODO

 * [ ] HTTPS in front of Jenkins
 * [ ] Route53/DNS
 * [ ] Backup/Restore
 * [ ] Load Balancing
 * [ ] Scaling Groups
 * [ ] Logging to cloud watch
 * [ ] Cloud watch alerts
 * [ ] Grafana for dashboards
 * [ ] Azure module

## Scaling

Traditionally, we scale by auto scaling EC2s.
* Give the cluster a domain name
* Load balance between Jenkins controllers
* Let the Jenkins controller scale agents with a plugin

![Architecture](docs/architecture2.png)

However it would cost less if we used containers for both the controller and the agents. Alternatively we could deploy Jenkins in Kubernetes, which would keep resources at a minimum and scale up and down more naturally. Kubernetes also gives more metrics about what is happening within it.

## License

MIT, see [LICENSE](LICENSE).
