variable "name" {
  description = "Name used for the instance, key pair and security group."
  type        = string
  default     = "jenkins"
}

variable "release" {
  description = "Version tag added to every resource."
  type        = string
  default     = "1.0.0"
}

variable "instance_type" {
  description = "EC2 instance type. Jenkins needs at least 2 GB of memory. The default AMI is amd64, so Graviton types need ami_id set."
  type        = string
  default     = "t3.small"
}

variable "volume_size" {
  description = "Root volume size in GB."
  type        = number
  default     = 30
}

variable "public_key" {
  description = "SSH public key to log in to the instance as ubuntu, such as file(\"~/.ssh/id_ed25519.pub\")."
  type        = string
}

variable "allowed_ssh_cidrs" {
  description = "CIDR blocks allowed to SSH in. Use your own address, such as [\"203.0.113.10/32\"]."
  type        = list(string)

  validation {
    condition     = alltrue([for c in var.allowed_ssh_cidrs : can(cidrnetmask(c)) && try(cidrhost(c, 0) == split("/", c)[0], false)])
    error_message = "Every entry must be an IPv4 network block with no host bits set, such as 203.0.113.10/32 or 203.0.113.0/24."
  }
}

variable "allowed_web_cidrs" {
  description = "CIDR blocks allowed to reach Jenkins on port 8080."
  type        = list(string)

  validation {
    condition     = alltrue([for c in var.allowed_web_cidrs : can(cidrnetmask(c)) && try(cidrhost(c, 0) == split("/", c)[0], false)])
    error_message = "Every entry must be an IPv4 network block with no host bits set, such as 203.0.113.10/32 or 203.0.113.0/24."
  }
}

variable "subnet_id" {
  description = "Subnet to launch in. Leave unset for the default VPC's default subnet."
  type        = string
  default     = null

  validation {
    condition     = var.subnet_id == null || var.subnet_id != ""
    error_message = "Leave subnet_id unset rather than empty."
  }
}

variable "ami_id" {
  description = "AMI to use. Leave unset for the latest Ubuntu 24.04 LTS. Changes after the first apply are ignored, so a new image doesn't replace a running server."
  type        = string
  default     = null

  validation {
    condition     = var.ami_id == null || var.ami_id != ""
    error_message = "Leave ami_id unset rather than empty."
  }
}

variable "tags" {
  description = "Extra tags for every resource."
  type        = map(string)
  default     = {}
}
