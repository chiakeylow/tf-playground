output "instance_ids" {
  value = aws_instance.practice[*].id
}

output "private_ips" {
  value = aws_instance.practice[*].private_ip
}
