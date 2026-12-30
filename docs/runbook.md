# Operations Runbook

**Project:** Automated EC2 Provisioning, Configuration & Monitoring

This runbook covers deployment, verification, troubleshooting, cost monitoring, and cleanup.

## 1. Prerequisites

- AWS CLI configured with the `new-aws` profile
- Session Manager plugin, if you connect from the AWS CLI
- Terraform 1.5.0 or later
- Required AWS IAM permissions
- A valid notification email address
- Project variables set in `terraform.tfvars`

## 2. Deployment

Run all commands from the project root.

Initialize Terraform:

```bash
terraform init
```

Format and validate:

```bash
terraform fmt -recursive
terraform validate
```

Create a saved plan and review it carefully:

```bash
terraform plan -out=tfplan
```

Apply the saved plan. Terraform does **not** ask for confirmation at this step.

```bash
terraform apply tfplan
```

## 3. Post-Deployment Verification

### EC2

- Confirm the instance is running.
- Verify its instance type and Availability Zone.
- Get the public IP from `terraform output`.

### Nginx

Open `http://<EC2-PUBLIC-IP>` in a browser. The welcome page should appear once User Data completes.

### CloudWatch

- Open the CloudWatch dashboard.
- Check CPU and network metrics.
- Verify memory and disk metrics under the `CWAgent` namespace.
- Check all three alarms.

### SNS

- Confirm the email subscription.
- Verify that a notification arrives when an alarm changes state.

## 4. Troubleshooting

Before troubleshooting, verify that the EC2 instance appears as **Online** under AWS Systems Manager → Fleet Manager / Managed Nodes.

Use Systems Manager Session Manager to run commands on the instance.

### Instance not Online in Systems Manager

- Check that the instance role includes `AmazonSSMManagedInstanceCore` or equivalent permissions.
- Check that the instance has outbound internet access.
- Wait a few minutes after launch, then refresh.

### Nginx page not loading

- Check the instance state and that the Security Group allows port 80.
- Check User Data and Nginx:

```bash
sudo cloud-init status --long
sudo tail -n 50 /var/log/cloud-init-output.log
sudo systemctl status nginx
```

### CloudWatch metrics missing

- Check the instance IAM role permissions and the agent configuration.
- Check the agent status and logs:

```bash
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -m ec2 -a status
sudo tail -n 50 /opt/aws/amazon-cloudwatch-agent/logs/amazon-cloudwatch-agent.log
```

### Alarm shows OK but no data

The alarms treat missing data as not breaching, so OK alone does not prove that metrics are arriving. Check the metric graph for datapoints.

### SNS email not received

- Check that the subscription is confirmed.
- Check the spam or junk folder.
- Check that the alarm actions point to the correct SNS topic.

## 5. Cost Monitoring

- Monitor AWS credits and billing.
- Review EC2 runtime, EBS storage and public IPv4 charges.
- Review CloudWatch metric, alarm, and dashboard costs.
- Remove test resources when they are not needed.

An AWS budget sends alerts; it does not impose a hard spending limit.

## 6. Cleanup

When testing is complete:

```bash
terraform destroy
```

Review the destruction plan, confirm, and then verify in AWS that the resources are gone.

## 7. Important Notes

- Never commit AWS credentials.
- Never upload Terraform state or plan files.
- Keep `terraform.tfvars` local.
- Keep `.terraform.lock.hcl` in version control.
- Verify AWS resources before and after deployment.

## 8. Project Status

Last updated: 30 December 2026

- [x] `terraform init` and `terraform validate` succeed
- [x] All three alarms show OK
- [x] CPU and disk metrics have datapoints
- [x] SNS email received (manual CPU alarm state test)
- [ ] Nginx page loads
- [ ] Session Manager connection
- [ ] Memory metric and dashboard
- [ ] `terraform destroy` and resource cleanup