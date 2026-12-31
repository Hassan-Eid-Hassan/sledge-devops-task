# EC2 compute

resource "aws_security_group" "nodeApp" {
  name        = "${var.environment}-nodeApp-sg"
  description = "Security group for the Node App EC2 instance"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "HTTP from ALB"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.environment}-nodeApp-sg"
    Environment = var.environment
  }
}

# User data script (installs Node.js, fetches secrets, starts the app)
resource "aws_instance" "nodeApp" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.main[0].id
  vpc_security_group_ids = [aws_security_group.nodeApp.id]
  iam_instance_profile   = aws_iam_instance_profile.nodeApp.name

  user_data = base64encode(<<-EOT
    #!/bin/bash
    set -e

    # Install Node.js 20
    curl -fsSL https://rpm.nodesource.com/setup_20.x | bash -
    yum install -y nodejs

    # Install AWS CLI v2
    curl -fsSL https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip -o awscliv2.zip
    unzip -q awscliv2.zip
    ./aws/install

    # Create app directory
    mkdir -p /opt/nodeApp
    cd /opt/nodeApp

    # Fetch secrets from AWS Secrets Manager
    aws secretsmanager get-secret-value --secret-id ${var.secret_prefix}config \
      --query SecretString --output text > /opt/nodeApp/.env.config
    aws secretsmanager get-secret-value --secret-id ${var.secret_prefix}creds \
      --query SecretString --output text > /opt/nodeApp/.env.creds

    # Clone and install the app (replace with your S3 artifact URL or Git)
    git clone https://github.com/YOUR_ORG/sledge.git .
    npm ci --production

    # Create systemd service
    cat > /etc/systemd/system/nodeApp.service << 'SERVICE'
    [Unit]
    Description=Sledge Node App
    After=network.target

    [Service]
    Type=simple
    WorkingDirectory=/opt/nodeApp
    ExecStart=/usr/bin/node server.js
    Restart=always
    RestartSec=10
    EnvironmentFile=/opt/nodeApp/.env.config
    EnvironmentFile=/opt/nodeApp/.env.creds

    [Install]
    WantedBy=multi-user.target
    SERVICE

    systemctl daemon-reload
    systemctl enable nodeApp
    systemctl start nodeApp

    echo "Deployment complete at $(date)"
  EOT
  )

  tags = {
    Name        = "${var.environment}-nodeApp"
    Environment = var.environment
    Application = var.app_name
  }
}
