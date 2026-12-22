output "ec2_public_ip" {
  description = "Public IP web ec2"
  value       = aws_instance.web.public_ip

}