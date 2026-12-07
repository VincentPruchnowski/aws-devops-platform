# =========================================================
# Web server (public): HTTP/HTTPS from everyone, SSH from you
# =========================================================

resource "aws_security_group" "web" {
  name        = "${var.project}-web-sg"
  description = "Allow HTTP, HTTPS, and SSH access"
  vpc_id      = aws_vpc.main.id
  tags = {
    Name = "${var.project}-web-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "web_http" {
  security_group_id = aws_security_group.web.id
  description       = "Allow HTTP access"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "web_https" {
  security_group_id = aws_security_group.web.id
  description       = "Allow HTTPS access"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

resource "aws_vpc_security_group_ingress_rule" "web_ssh" {
  security_group_id = aws_security_group.web.id
  description       = "Allow SSH access from your IP"
  cidr_ipv4         = var.my_ip_cidr
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}

# =========================================================
# PostgreSQL (private): only from the web server
# =========================================================

resource "aws_security_group" "db" {
  name        = "${var.project}-db-sg"
  description = "Allow PostgreSQL access from the web server"
  vpc_id      = aws_vpc.main.id
  tags = {
    Name = "${var.project}-db-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "db_postgres" {
  security_group_id            = aws_security_group.db.id
  description                  = "Allow PostgreSQL access from the web server"
  referenced_security_group_id = aws_security_group.web.id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
}

resource "aws_vpc_security_group_ingress_rule" "db_ssh" {
  security_group_id            = aws_security_group.db.id
  description                  = "Allow SSH access from the web server"
  referenced_security_group_id = aws_security_group.web.id
  ip_protocol                  = "tcp"
  from_port                    = 22
  to_port                      = 22
}

# =========================================================
# Elasticsearch + Kibana (private)
# =========================================================

resource "aws_security_group" "elastic" {
  name        = "${var.project}-elastic-sg"
  description = "Allow Elasticsearch and Kibana access from the web and db server"
  vpc_id      = aws_vpc.main.id
  tags = {
    Name = "${var.project}-elastic-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "elastic_from_web" {
  security_group_id            = aws_security_group.elastic.id
  description                  = "Elasticsearch from web server (Filebeat/Metricbeat)"
  referenced_security_group_id = aws_security_group.web.id
  ip_protocol                  = "tcp"
  from_port                    = 9200
  to_port                      = 9200
}

resource "aws_vpc_security_group_ingress_rule" "elastic_from_db" {
  security_group_id            = aws_security_group.elastic.id
  description                  = "Elasticsearch from db server (Filebeat/Metricbeat)"
  referenced_security_group_id = aws_security_group.db.id
  ip_protocol                  = "tcp"
  from_port                    = 9200
  to_port                      = 9200
}

resource "aws_vpc_security_group_ingress_rule" "kibana" {
  security_group_id            = aws_security_group.elastic.id
  description                  = "Kibana via SSH tunnel through the web server"
  referenced_security_group_id = aws_security_group.web.id
  ip_protocol                  = "tcp"
  from_port                    = 5601
  to_port                      = 5601
}

resource "aws_vpc_security_group_ingress_rule" "elastic_ssh" {
  security_group_id            = aws_security_group.elastic.id
  description                  = "SSH access from the web server"
  referenced_security_group_id = aws_security_group.web.id
  ip_protocol                  = "tcp"
  from_port                    = 22
  to_port                      = 22
}

# =========================================================
# Outgoing traffic: allowed for all servers (updates, packages)
# =========================================================

resource "aws_vpc_security_group_egress_rule" "web_all" {
  security_group_id = aws_security_group.web.id
  description       = "Allow all outbound traffic"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_egress_rule" "db_all" {
  security_group_id = aws_security_group.db.id
  description       = "Allow all outbound traffic"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_egress_rule" "elastic_all" {
  security_group_id = aws_security_group.elastic.id
  description       = "Allow all outbound traffic"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
