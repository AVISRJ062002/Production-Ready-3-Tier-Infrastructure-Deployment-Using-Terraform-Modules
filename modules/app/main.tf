locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

data "aws_ssm_parameter" "amazon_linux_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_security_group" "this" {
  name        = "${local.name_prefix}-app-sg"
  description = "Allow application traffic only from the web tier."
  vpc_id      = var.vpc_id

  ingress {
    description     = "Allow backend traffic from the web tier security group."
    from_port       = var.app_port
    to_port         = var.app_port
    protocol        = "tcp"
    security_groups = [var.web_security_group_id]
  }

  egress {
    description = "Allow outbound traffic via the NAT gateway."
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${local.name_prefix}-app-sg"
    Tier = "app"
  })
}

resource "aws_instance" "this" {
  ami                         = data.aws_ssm_parameter.amazon_linux_ami.value
  instance_type               = var.instance_type
  subnet_id                   = var.private_subnet_id
  vpc_security_group_ids      = [aws_security_group.this.id]
  associate_public_ip_address = false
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
    dnf install -y nodejs

    mkdir -p /opt/app

    cat > /opt/app/index.js <<'NODE'
    const http = require('http');
    const os = require('os');

    const port = ${var.app_port};

    const server = http.createServer((req, res) => {
      const body = {
        tier: 'application',
        status: 'healthy',
        hostname: os.hostname(),
        path: req.url,
        message: 'Private application tier is running behind the web tier.'
      };

      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify(body, null, 2));
    });

    server.listen(port, '0.0.0.0', () => {
      console.log(`App tier listening on $${port}`);
    });
    NODE

    cat > /etc/systemd/system/app-tier.service <<'SERVICE'
    [Unit]
    Description=Node.js app tier service
    After=network.target

    [Service]
    Type=simple
    WorkingDirectory=/opt/app
    ExecStart=/usr/bin/node /opt/app/index.js
    Restart=always
    RestartSec=5
    User=root

    [Install]
    WantedBy=multi-user.target
    SERVICE

    systemctl daemon-reload
    systemctl enable --now app-tier.service
  EOF

  tags = merge(var.tags, {
    Name = "${local.name_prefix}-app-ec2"
    Tier = "app"
  })
}
