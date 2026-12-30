# System Architecture

**Project:** Automated EC2 Provisioning, Configuration & Monitoring

## 1. Architecture Overview

This project uses Terraform to provision and manage AWS infrastructure through reusable modules, divided into three main parts:

- **Networking:** Creates the VPC, public subnet, Internet Gateway, route table, and Security Group.
- **EC2:** Provisions an Ubuntu 24.04 instance with IAM permissions and automated startup configuration.
- **Monitoring:** Creates CloudWatch alarms, a monitoring dashboard, and an SNS notification topic.

### Architecture Diagram

```mermaid
flowchart TD
    User[User] --> TF[Terraform]
    TF --> Network[Networking Module]
    TF --> Compute[EC2 Module]
    TF --> Monitoring[Monitoring Module]

    Network --> VPC[VPC and Public Subnet]
    Compute --> EC2[Ubuntu EC2 Instance]
    VPC -->|hosts| EC2
    EC2 --> Agent[CloudWatch Agent]

    Agent --> CW[Amazon CloudWatch]
    EC2 --> CW
    Monitoring --> CW

    CW --> Dashboard[CloudWatch Dashboard]
    CW --> Alarms[CloudWatch Alarms]
    Alarms --> SNS[Amazon SNS]
    SNS --> Email[Email Notifications]
```

## 2. Network Architecture

- VPC CIDR: `10.0.0.0/16`
- Public subnet CIDR: `10.0.1.0/24`
- Availability Zone: `us-east-2a`
- The Internet Gateway provides internet connectivity.
- The route table directs outbound traffic through the Internet Gateway.
- Public IP assignment is enabled for instances launched in the public subnet.
- The Security Group permits inbound HTTP traffic on port 80.
- The Security Group allows outbound traffic, used for package installation, Systems Manager and CloudWatch.
- SSH inbound access is not enabled.

## 3. Compute Architecture

The EC2 module provisions:

- Ubuntu Server 24.04 LTS (64-bit)
- Instance type `t3.micro`
- Encrypted 8 GB gp3 root volume
- IAM role and instance profile
- Systems Manager and CloudWatch Agent permissions
- IMDSv2 enforcement

## 4. Automated Configuration

EC2 User Data runs during instance initialization. The startup script:

1. Updates Ubuntu packages.
2. Installs Nginx and supporting utilities.
3. Enables and starts the Nginx service.
4. Creates a custom HTML welcome page.
5. Installs the Amazon CloudWatch Agent.
6. Configures memory and disk metric collection.
7. Starts the CloudWatch Agent.

No manual SSH configuration is required.

## 5. Monitoring Architecture

CloudWatch monitors CPU utilization, instance status checks, disk utilization, memory utilization, and network traffic.

| Alarm | Metric (namespace) | Condition | Evaluation |
|---|---|---|---|
| High CPU | `CPUUtilization` (AWS/EC2) | Above 70% | 2 of 2 periods, 5 min each |
| Status check | `StatusCheckFailed_Instance` (AWS/EC2) | Above 0 | 2 of 2 periods, 1 min each |
| High disk | `disk_used_percent` (CWAgent) | Above 80% | 2 of 2 periods, 5 min each |

Missing data is treated as not breaching. Memory is collected and shown on the dashboard but has no alarm.

Amazon SNS sends email notifications for alarm state changes. The email subscription must be confirmed first.

## 6. Security Design

- IAM roles provide instance-level AWS permissions.
- SSH port 22 remains closed.
- Systems Manager permissions support secure administration.
- IMDSv2 is required.
- EBS root storage is encrypted.
- Terraform state and sensitive configuration files are excluded from Git.

## 7. Infrastructure Lifecycle

`Initialize → Plan → Apply → Monitor → Destroy`

This approach provides repeatable deployments and controlled resource management.

## 8. AWS Region & Availability Zone

The project is currently configured for:

- **AWS Region:** `us-east-2` (US East, Ohio)
- **Availability Zone:** `us-east-2a`

**Important:** The Availability Zone is set as a default value in `modules/networking/variables.tf`. If you change `aws_region`, you must also change `availability_zone` to a zone in the new region before deployment.