# Automated EC2 Provisioning, Configuration & Monitoring

<p align="center">
  <strong>Infrastructure as Code · AWS · Terraform · CloudWatch</strong>
</p>

<p align="center">
  <a href="https://github.com/shivang-sudo/automated-ec2-provisioning-monitoring">
    <img src="https://img.shields.io/badge/Project-Terraform%20%7C%20AWS-7B42BC?style=for-the-badge&logo=terraform&logoColor=white" alt="Terraform and AWS project" />
  </a>
  <img src="https://img.shields.io/badge/AWS-us--east--2-orange?style=for-the-badge&logo=amazonaws&logoColor=white" alt="AWS region" />
  <img src="https://img.shields.io/badge/Status-Tested%20%26%20Cleaned%20Up-success?style=for-the-badge" alt="Project status" />
</p>

A hands-on DevOps project that uses **Terraform** to provision AWS infrastructure, automatically configure an Ubuntu EC2 instance, and monitor system health with **Amazon CloudWatch** and **Amazon SNS**.

The goal is to make infrastructure repeatable, reduce manual server configuration, and demonstrate a complete infrastructure lifecycle—from provisioning and monitoring to cleanup.

---

## 📸 Demo

<table>
  <tr>
    <th>Live web page</th>
    <th>CloudWatch dashboard</th>
  </tr>
  <tr>
    <td width="50%"><img src="screenshots/07-ec2-nginx-webpage.png" alt="Nginx welcome page on EC2" /></td>
    <td width="50%"><img src="screenshots/08-cloudwatch-dashboard-overview.png" alt="CloudWatch dashboard" /></td>
  </tr>
</table>

> ✅ **17 resources** provisioned with Terraform · 📊 **4** dashboard widgets · 🚨 **3** alarms · 🧹 destroyed after testing

---

## Table of contents

- [Demo](#-demo)
- [Project highlights](#-project-highlights)
- [Architecture](#-architecture)
- [Technology stack](#-technology-stack)
- [Infrastructure details](#-infrastructure-details)
- [Monitoring and alerting](#-monitoring-and-alerting)
- [Project structure](#-project-structure)
- [Screenshots](#-screenshots)
- [Prerequisites](#-prerequisites)
- [Deployment](#-deployment)
- [Verification](#-verification)
- [Security and cost notes](#-security-and-cost-notes)
- [Cleanup](#-cleanup)
- [Future improvements](#-future-improvements)
- [Documentation](#-documentation)
- [Author](#-author)

## 🚀 Project highlights

- **Infrastructure as Code:** AWS resources are provisioned through reusable Terraform modules.
- **Automated server setup:** EC2 User Data installs and configures Nginx and the CloudWatch Agent.
- **No SSH exposure:** The Security Group does not allow inbound SSH; Systems Manager permissions are configured for secure administration.
- **Centralized monitoring:** CloudWatch dashboard displays CPU, network, memory, and disk metrics.
- **Proactive alerts:** CloudWatch alarms publish state-change notifications through SNS email.
- **Lifecycle management:** Terraform plan, apply, validation, drift check, and destroy workflows were tested.

## 🏗️ Architecture

The solution is organized into three Terraform modules:

1. **Networking** — VPC, public subnet, Internet Gateway, route table, and Security Group.
2. **EC2** — Ubuntu instance, IAM role/profile, encrypted root volume, and automated User Data configuration.
3. **Monitoring** — CloudWatch dashboard, alarms, and SNS notification topic.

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

## 🧰 Technology stack

| Technology | Purpose |
|---|---|
| Terraform | Infrastructure as Code and reusable modules |
| Amazon EC2 | Compute instance |
| Amazon VPC | Network isolation and connectivity |
| AWS IAM | Instance role and permissions |
| AWS Systems Manager | Secure instance administration |
| Amazon CloudWatch | Metrics, dashboard, and alarms |
| Amazon SNS | Email notifications |
| Ubuntu 24.04 LTS | EC2 operating system |
| Nginx | Web server |
| Bash / EC2 User Data | Automated instance configuration |
| Git & GitHub | Version control and project hosting |

## ⚙️ Infrastructure details

| Component | Configuration |
|---|---|
| AWS Region | `us-east-2` (US East – Ohio) |
| Availability Zone | `us-east-2a` |
| VPC CIDR | `10.0.0.0/16` |
| Public subnet CIDR | `10.0.1.0/24` |
| EC2 operating system | Ubuntu Server 24.04 LTS |
| Instance type | `t3.micro` |
| Root volume | 8 GB encrypted gp3 |
| Web access | HTTP (port 80) |
| SSH access | Not allowed inbound |

The EC2 User Data script updates packages, installs and starts Nginx, creates a custom welcome page, installs the CloudWatch Agent, and configures memory and disk metric collection.

## 📊 Monitoring and alerting

The CloudWatch dashboard includes CPU utilization, network traffic, memory usage, and disk utilization.

| Alarm | Metric | Threshold | Evaluation |
|---|---|---:|---|
| High CPU | `CPUUtilization` (AWS/EC2) | Above 70% | 2 of 2 × 5-minute periods |
| Instance status check | `StatusCheckFailed_Instance` (AWS/EC2) | Above 0 | 2 of 2 × 1-minute periods |
| High disk | `disk_used_percent` (CWAgent) | Above 80% | 2 of 2 × 5-minute periods |

Amazon SNS sends email notifications for alarm state changes. The email subscription must be confirmed before notifications can be received.

**Testing note:** SNS notification and recovery emails were verified by manually changing an alarm state. This was a notification workflow test, not a real CPU stress test.

## 📁 Project structure

```text
automated-ec2-provisioning-monitoring/
├── docs/
│   ├── architecture.md
│   └── runbook.md
├── modules/
│   ├── ec2/
│   ├── monitoring/
│   └── networking/
├── scripts/
│   └── user-data.sh
├── screenshots/
│   ├── 01-project-structure.png
│   ├── ...
│   └── 19-terraform-destroy-success.png
├── .gitignore
├── .terraform.lock.hcl
├── main.tf
├── outputs.tf
├── providers.tf
├── variables.tf
├── versions.tf
└── README.md
```

## 🖼️ Screenshots

Evidence captured during deployment, monitoring, validation, and cleanup:

<details>
<summary><strong>EC2 deployment and application</strong></summary>

![Terraform apply success](screenshots/03-terraform-apply-success.png)

![EC2 Nginx welcome page](screenshots/07-ec2-nginx-webpage.png)

</details>

<details>
<summary><strong>CloudWatch dashboard and alarms</strong></summary>

![CloudWatch dashboard](screenshots/08-cloudwatch-dashboard-overview.png)

![CloudWatch alarms overview](screenshots/10-alarms-overview.png)

</details>

<details>
<summary><strong>SNS notification and recovery email</strong></summary>

![SNS alarm notification](screenshots/14-sns-email-alert.png)

![SNS recovery notification](screenshots/15-sns-alarm-recovery-email.png)

</details>

<details>
<summary><strong>Terraform validation and cleanup</strong></summary>

![Terraform final validation](screenshots/17-terraform-final-validation.png)

![Terraform destroy success](screenshots/19-terraform-destroy-success.png)

</details>

[View all 19 project screenshots](screenshots/)

## ✅ Prerequisites

- An AWS account and an IAM identity with the required permissions.
- AWS CLI installed and configured.
- Terraform 1.5.0 or later.
- Git installed.
- A valid email address for SNS notifications.

## 🚀 Deployment

### 1. Clone the repository

```bash
git clone https://github.com/shivang-sudo/automated-ec2-provisioning-monitoring.git
cd automated-ec2-provisioning-monitoring
```

### 2. Configure AWS CLI

This project was developed using the AWS CLI profile `new-aws`. If your profile has a different name, update the provider configuration accordingly.

```bash
aws sts get-caller-identity --profile new-aws
```

### 3. Configure Terraform variables

Create a local `terraform.tfvars` file in the project root. Do not commit this file.

```hcl
aws_region         = "us-east-2"
project_name       = "automated-ec2-monitoring"
environment        = "dev"
notification_email = "your-email@example.com"
```

Use values that match the variables defined in the repository. The Availability Zone is configured separately in `modules/networking/variables.tf`; if you change the AWS region, select a valid Availability Zone in that region too.

### 4. Initialize and validate

```bash
terraform init
terraform fmt -recursive
terraform validate
```

### 5. Review and apply

Create and inspect a saved execution plan before provisioning resources:

```bash
terraform plan -out=tfplan
terraform apply tfplan
```

Terraform applies the saved plan without asking for a second confirmation. Review the plan carefully before running the apply command.

### 6. Confirm SNS subscription

Open the confirmation email sent by Amazon SNS and confirm the subscription.

## 🔍 Verification

After deployment:

1. Confirm the EC2 instance is running in the AWS Console.
2. Open `http://<EC2-PUBLIC-IP>` and verify the Nginx welcome page.
3. Check CloudWatch Agent memory and disk metrics.
4. Open the CloudWatch dashboard and inspect the available graphs.
5. Verify all three CloudWatch alarms.
6. Confirm SNS email notifications and recovery notifications.

Refer to the [Operations Runbook](docs/runbook.md) for detailed verification and troubleshooting commands.

## 🔐 Security and cost notes

- No inbound SSH rule is configured.
- IAM roles provide instance-level AWS permissions.
- IMDSv2 is enforced.
- The root EBS volume is encrypted.
- Terraform state, plan files, and `terraform.tfvars` must remain out of version control.
- Keep `.terraform.lock.hcl` committed for provider dependency consistency.
- AWS services can incur charges. Monitor credits and billing, including EC2, EBS, public IPv4, CloudWatch metrics, alarms, and dashboards.
- An AWS Budget sends alerts; it does not cap or stop spending.

## 🧹 Cleanup

When testing is complete, remove the Terraform-managed resources:

```bash
terraform destroy
```

Review the proposed destruction and confirm when ready. Then verify in the AWS Console that the resources have been removed.

**Recorded project outcome:** Terraform destroy completed successfully, all 17 Terraform-managed resources were destroyed, and AWS resource cleanup checks were performed.

## 🔭 Future improvements

- Add an Application Load Balancer and Auto Scaling Group across multiple Availability Zones.
- Collect Nginx and system logs in CloudWatch Logs.
- Add CI/CD checks for Terraform formatting, validation and plan review.
- Use a remote Terraform backend with state locking.

## 📚 Documentation

- [System Architecture](docs/architecture.md)
- [Operations Runbook](docs/runbook.md)
- [Project screenshots and evidence](screenshots/)

## 👨‍💻 Author

**Shivang Singh Sikarwar**

- GitHub: [@shivang-sudo](https://github.com/shivang-sudo)
- LinkedIn: [Shivang Singh](https://www.linkedin.com/in/shivang-singh-quicklearner/)

---

<p align="center">
  Built as a hands-on project to practice AWS, Terraform, automation, and cloud monitoring.
</p>
