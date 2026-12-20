output "public_ip" {
  description = "Elastic IP of the Jenkins server."
  value       = aws_eip.jenkins.public_ip
}

output "jenkins_url" {
  description = "Jenkins web UI."
  value       = "http://${aws_eip.jenkins.public_ip}:8080"
}

output "instance_id" {
  description = "EC2 instance id."
  value       = aws_instance.jenkins.id
}

output "security_group_id" {
  description = "Security group id."
  value       = aws_security_group.jenkins.id
}
