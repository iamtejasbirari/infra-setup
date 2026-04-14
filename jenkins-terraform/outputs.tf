output "jenkins_url" {
  value = "http://${aws_eip.jenkins_eip.public_ip}:8080"
}

output "ssh_command" {
  value = "ssh ubuntu@${aws_eip.jenkins_eip.public_ip}"
}