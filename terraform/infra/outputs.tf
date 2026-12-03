output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_id" {
  value = aws_subnet.public.id
}

output "private_subnet_id" {
  value = aws_subnet.private.id
}

output "nat_public_ip" {
  description = "Public IP used by the private servers to reach the internet"
  value       = aws_eip.nat.public_ip
}
