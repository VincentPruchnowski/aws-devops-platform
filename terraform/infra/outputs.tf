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

output "web_public_ip" {
  description = "Public IP of the web server"
  value       = aws_instance.web.public_ip
}

output "db_private_ip" {
  description = "Private IP of the PostgreSQL server"
  value       = aws_instance.db.private_ip
}

output "elastic_private_ip" {
  description = "Private IP of the Elasticsearch + Kibana server"
  value       = aws_instance.elastic.private_ip
}

output "photos_bucket_name" {
  description = "Name of the S3 bucket used to store photos"
  value       = aws_s3_bucket.photos.bucket
}
