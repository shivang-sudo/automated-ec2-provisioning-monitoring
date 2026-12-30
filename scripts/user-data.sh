#!/bin/bash

# Log User Data execution
exec > >(tee -a /var/log/user-data.log) 2>&1

set -euxo pipefail

echo "Starting EC2 automated configuration..."

# Update Ubuntu packages
apt-get update -y

# Install Nginx and required utilities
apt-get install -y nginx curl wget unzip

# Enable and start Nginx
systemctl enable nginx
systemctl start nginx

# Create custom welcome page
cat > /var/www/html/index.html <<'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Automated EC2 Monitoring</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #101827;
            color: white;
            text-align: center;
            padding-top: 100px;
        }
        h1 {
            color: #38bdf8;
        }
        .card {
            display: inline-block;
            padding: 30px;
            border-radius: 12px;
            background: #1e293b;
        }
    </style>
</head>
<body>
    <div class="card">
        <h1>Automated EC2 Provisioning</h1>
        <h2>Ubuntu 24.04 LTS</h2>
        <p>Nginx installed automatically using Terraform User Data.</p>
        <p>EC2 automated configuration is running.</p>
    </div>
</body>
</html>
EOF

# Download CloudWatch Agent
wget -q https://amazoncloudwatch-agent.s3.amazonaws.com/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb \
  -O /tmp/amazon-cloudwatch-agent.deb

# Install CloudWatch Agent
dpkg -i -E /tmp/amazon-cloudwatch-agent.deb

# Create configuration directory
mkdir -p /opt/aws/amazon-cloudwatch-agent/etc

# Configure CloudWatch Agent
cat > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json <<'EOF'
{
  "agent": {
    "metrics_collection_interval": 60,
    "run_as_user": "root"
  },
  "metrics": {
    "namespace": "CWAgent",
    "append_dimensions": {
      "InstanceId": "${aws:InstanceId}"
    },
    "aggregation_dimensions": [
      ["InstanceId"]
    ],
    "metrics_collected": {
      "mem": {
        "measurement": [
          "mem_used_percent"
        ],
        "metrics_collection_interval": 60
      },
      "disk": {
        "measurement": [
          "used_percent"
        ],
        "resources": [
          "/"
        ],
        "metrics_collection_interval": 60
      }
    }
  }
}
EOF

# Start CloudWatch Agent
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config \
  -m ec2 \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json \
  -s

echo "EC2 automated configuration completed successfully."
