output "public_ip" {
  value = module.jenkins.public_ip
}

output "jenkins_url" {
  value = module.jenkins.jenkins_url
}

output "instance_id" {
  value = module.jenkins.instance_id
}

output "security_group_id" {
  value = module.jenkins.security_group_id
}
