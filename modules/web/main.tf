locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

data "aws_ssm_parameter" "amazon_linux_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_security_group" "this" {
  name        = "${local.name_prefix}-web-sg"
  description = "Allow inbound HTTP and HTTPS traffic to the web tier."
  vpc_id      = var.vpc_id

  ingress {
    description = "Allow HTTP from approved CIDR blocks."
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = var.web_ingress_cidr_blocks
  }

  ingress {
    description = "Allow HTTPS from approved CIDR blocks."
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = var.web_ingress_cidr_blocks
  }

  egress {
    description = "Allow outbound traffic for package installation and updates."
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${local.name_prefix}-web-sg"
    Tier = "web"
  })
}

resource "aws_instance" "this" {
  ami                         = data.aws_ssm_parameter.amazon_linux_ami.value
  instance_type               = var.instance_type
  subnet_id                   = var.public_subnet_id
  vpc_security_group_ids      = [aws_security_group.this.id]
  associate_public_ip_address = true
  user_data_replace_on_change = true

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    encrypted   = true
    volume_type = "gp3"
    volume_size = var.root_volume_size
  }

  user_data = <<-EOF
    #!/bin/bash
    set -euxo pipefail

    dnf update -y
    dnf install -y nginx openssl

    mkdir -p /etc/nginx/ssl

    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
      -keyout /etc/nginx/ssl/nginx-selfsigned.key \
      -out /etc/nginx/ssl/nginx-selfsigned.crt \
      -subj "/CN=${local.name_prefix}.local"

    cat > /usr/share/nginx/html/index.html <<'HTML'
    <!DOCTYPE html>
    <html lang="en">
    <head>
      <meta charset="UTF-8">
      <meta name="viewport" content="width=device-width, initial-scale=1.0">
      <title>3-Tier AWS Web Tier</title>
      <style>
        body { font-family: Arial, sans-serif; background: #0b172a; color: #f8fafc; margin: 0; }
        .wrap { max-width: 860px; margin: 64px auto; padding: 32px; }
        .card { background: #132238; border: 1px solid #335172; border-radius: 16px; padding: 32px; }
        h1 { margin-top: 0; color: #7dd3fc; }
        code { color: #fde68a; }
      </style>
    </head>
    <body>
      <div class="wrap">
        <div class="card">
          <h1>Web Tier Ready</h1>
          <p>This Nginx server is running in a public subnet inside the custom Terraform-managed VPC.</p>
          <p>HTTP and HTTPS are enabled. In a real production rollout, replace the self-signed certificate with ACM and an Application Load Balancer.</p>
          <p>Backend connectivity is intentionally isolated to the private application tier.</p>
          <p><strong>Provisioned by:</strong> Terraform modular 3-tier project</p>
        </div>
      </div>
    </body>
    </html>
    HTML

    rm -f /etc/nginx/conf.d/default.conf

    cat > /etc/nginx/conf.d/3tier.conf <<'NGINX'
    server {
        listen 80 default_server;
        listen [::]:80 default_server;
        server_name _;
        root /usr/share/nginx/html;
        index index.html;

        location / {
            try_files $uri $uri/ =404;
        }
    }

    server {
        listen 443 ssl default_server;
        listen [::]:443 ssl default_server;
        server_name _;
        root /usr/share/nginx/html;
        index index.html;

        ssl_certificate     /etc/nginx/ssl/nginx-selfsigned.crt;
        ssl_certificate_key /etc/nginx/ssl/nginx-selfsigned.key;
        ssl_protocols       TLSv1.2 TLSv1.3;

        location / {
            try_files $uri $uri/ =404;
        }
    }
    NGINX

    nginx -t
    systemctl enable --now nginx
  EOF

  tags = merge(var.tags, {
    Name = "${local.name_prefix}-web-ec2"
    Tier = "web"
  })
}
