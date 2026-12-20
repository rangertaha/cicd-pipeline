variable "region" {
  description = "AWS region."
  type        = string
  default     = "us-east-2"
}

variable "public_key_path" {
  description = "SSH public key file."
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "allowed_cidrs" {
  description = "CIDR blocks allowed to reach SSH and Jenkins, such as [\"203.0.113.10/32\"]."
  type        = list(string)
}
