output "instance_id" {
  description = "ID of the builder EC2 instance"
  value       = aws_instance.builder.id
}

output "public_ip" {
  description = "Public IP address of the builder server"
  value       = aws_instance.builder.public_ip
}

output "security_group_id" {
  description = "ID of the builder security group"
  value       = aws_security_group.builder.id
}

output "ssh_private_key_path" {
  description = "Local path to the SSH private key"
  value       = "~/.ssh/devops-builder"
}

output "ssh_command" {
  description = "SSH command to connect to the builder server"
  value       = "ssh -i ~/.ssh/devops-builder ubuntu@${aws_instance.builder.public_ip}"
}