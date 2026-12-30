# Automated EC2 Provisioning, Configuration & Monitoring

An Infrastructure as Code (IaC) project that automates AWS EC2 provisioning, server configuration, and infrastructure monitoring using Terraform, Amazon CloudWatch, and SNS.

## Project Overview

This project demonstrates how to provision and configure an AWS EC2 instance automatically without manually configuring the server through SSH.

Terraform manages the infrastructure, while EC2 User Data installs and configures Nginx and the Amazon CloudWatch Agent during instance startup.

CloudWatch monitors system performance and generates alerts when configured thresholds are breached.

## Architecture

The infrastructure includes:

- Amazon VPC and public subnet
- Internet Gateway and route table
- Security Group
- Ubuntu 24.04 LTS EC2 instance
- IAM role and instance profile
- AWS Systems Manager permissions
- Amazon CloudWatch Agent
- CloudWatch alarms and dashboard
- Amazon SNS email notifications

## AWS Services and Tools

| Service / Tool | Purpose |
|---|---|
| Amazon EC2 | Virtual server hosting |
| Amazon VPC | Network isolation |
| IAM | Access management |
| AWS Systems Manager | Secure instance management |
| Amazon CloudWatch | Metrics, alarms and dashboard |
| Amazon SNS | Email notifications |
| Terraform | Infrastructure automation |
| Bash | Server setup through User Data |
| Nginx | Web server |

## Project Structure

```text
automated-ec2-monitoring/
├── docs/
│   ├── architecture.md
│   └── runbook.md
├── modules/
│   ├── ec2/
│   ├── monitoring/
│   └── networking/
├── scripts/
│   └── user-data.sh
├── .gitignore
├── .terraform.lock.hcl
├── main.tf
├── outputs.tf
├── providers.tf
├── variables.tf
├── versions.tf
└── README.md
```

More details: [Architecture](docs/architecture.md) · [Runbook](docs/runbook.md)

## Monitoring Configuration

The project includes the following CloudWatch alarms:

1. **CPU Utilization:** Triggers when average CPU utilization exceeds 70%.
2. **Instance Status Check:** Detects EC2 instance status check failures.
3. **Disk Utilization:** Triggers when disk usage exceeds 80%.

The CloudWatch dashboard displays CPU utilization, network traffic, memory usage, and disk utilization.

Amazon SNS is configured to send email notifications for alarm state changes. Email subscription confirmation is required.

## Security Features

- No SSH port exposed in the Security Group.
- AWS Systems Manager for secure instance management.
- IAM role with required EC2 permissions.
- IMDSv2 enforced for instance metadata access.
- Encrypted 8 GB gp3 root EBS volume.
- Terraform state, plan files, and sensitive variable files excluded from Git.

## Prerequisites

- AWS account with available credits or appropriate service access.
- AWS CLI installed and configured.
- Terraform installed (version 1.5.0 or later).
- Git installed.
- An AWS IAM identity with the required permissions.

## Deployment

Clone the repository:

```bash
git clone https://github.com/shivang-sudo/automated-ec2-monitoring.git
cd automated-ec2-monitoring
```

This project uses the AWS CLI profile `new-aws`. If your profile name is different, update it in `providers.tf`.

```bash
aws sts get-caller-identity --profile new-aws
```

Create a local `terraform.tfvars` file and set your notification email address:

```hcl
aws_region         = "us-east-2"
project_name       = "automated-ec2-monitoring"
environment        = "dev"
notification_email = "your-email@example.com"
```

Initialize and validate the configuration:

```bash
terraform init
terraform fmt -recursive
terraform validate
```

Review the infrastructure plan:

```bash
terraform plan
```

After reviewing the resources and estimated costs, deploy:

```bash
terraform apply
```

Confirm the SNS email subscription using the confirmation email sent by AWS.

## Verification

After deployment:

1. Check the EC2 instance state in the AWS Console.
2. Open the EC2 public IP address in a browser to verify the Nginx web page.
3. Verify CloudWatch Agent metrics.
4. Check the CloudWatch dashboard.
5. Verify alarm configurations.
6. Confirm SNS email notifications.

## Cleanup

To remove the resources created by Terraform:

```bash
terraform destroy
```

Review the deletion plan and confirm when ready.

Note: CloudWatch, public IPv4 addresses, EBS storage, and other AWS resources may incur costs. Monitor AWS credits and billing throughout the project.

## Author

**Shivang Singh Sikarwar**

- GitHub: [@shivang-sudo](https://github.com/shivang-sudo)
- LinkedIn: [Shivang Singh](https://www.linkedin.com/in/shivang-singh-quicklearner/)