# EC2 + Amazon ECR + CloudWatch Deployment Lab

A Terraform learning project that deploys the existing Node.js Docker image from Amazon ECR onto an Amazon Linux 2023 EC2 instance, streams container logs to CloudWatch Logs, and creates EC2 CPU and status-check alarms.

**Important: this project is not deployed.** Terraform is deliberately disabled by default. No AWS resources are created unless both `enable_ec2 = true` and `cost_approval = "I_UNDERSTAND_AWS_CHARGES"` are explicitly set. Review current AWS pricing before enabling anything. EC2 compute, EBS storage, public IPv4, CloudWatch log ingestion/storage, and alarms may incur charges.

## Architecture

1. GitHub Actions builds and publishes the container image to the existing ECR repository.
2. Terraform (when explicitly enabled) creates an EC2 instance, security group, IAM role/profile, CloudWatch log group, and two CloudWatch alarms.
3. EC2 uses its instance role to authenticate to ECR and pull the image; no static AWS access keys are placed on the instance.
4. Docker runs the Node.js app on port 80 and sends container stdout/stderr to CloudWatch Logs using the `awslogs` driver.
5. CloudWatch monitors EC2 CPU utilization and instance status checks.

## Existing image

- Region: `ap-south-1`
- ECR image: `079131597175.dkr.ecr.ap-south-1.amazonaws.com/nodejs-app:latest`
- Application container port: `3000`
- Public demo endpoint after a real deployment: `http://EC2_PUBLIC_DNS/health`

## Files

- `main.tf`: EC2, security group, IAM, log group, and CloudWatch alarms.
- `variables.tf`: deployment gate and configurable inputs.
- `outputs.tf`: instance ID, URL, log group, and alarm names.
- `user_data.sh.tftpl`: installs Docker, logs in to ECR through the instance role, pulls the image, and starts the container with CloudWatch logging.
- `terraform.tfvars.example`: safe default example.

## Validate without deploying

The repository includes a GitHub Actions workflow that runs formatting and Terraform validation only; it does not authenticate to AWS or provision resources.

Install Terraform and AWS CLI in a suitable environment, then:

```bash
terraform init -backend=false
terraform fmt -check -recursive
terraform validate
terraform plan
```

With the defaults, `terraform plan` should not propose billable infrastructure because the deployment gate is off. Do not apply the default configuration expecting a running app.

## Optional real deployment — only after budget approval

1. Check current AWS pricing for EC2, EBS, public IPv4, CloudWatch Logs, and CloudWatch alarms in `ap-south-1`.
2. Confirm the ECR image exists and the AWS account is correct.
3. Copy `terraform.tfvars.example` to `terraform.tfvars`.
4. Set `enable_ec2 = true`, set `cost_approval = "I_UNDERSTAND_AWS_CHARGES"`, and replace `http_ingress_cidr` with your own public IP followed by `/32`.
5. Run `terraform plan` and inspect every resource and estimated cost before applying.
6. Only if you accept the charges, run `terraform apply`.
7. Test `http://EC2_PUBLIC_DNS/health`; inspect the CloudWatch log group and alarms.
8. When finished, run `terraform destroy` and confirm the resources are removed. Check the AWS billing console for any remaining resources or charges.

## Security notes

- The EC2 instance uses an IAM instance profile; no long-lived AWS access keys are stored in GitHub or user data.
- IMDSv2 is required.
- SSH ingress is not opened.
- The HTTP ingress CIDR is configurable; use a narrow CIDR for testing.
- The IAM policy grants ECR pull and CloudWatch log-write actions. Review it before use.
- The ECR authorization token action requires `Resource = "*"`; image pull actions are scoped by AWS evaluation to repository permissions where applicable.

## Verification status

- Terraform source added to the GitHub repository.
- **Not yet validated with Terraform CLI in this environment.**
- **Not deployed to AWS.**
- No EC2 instance, CloudWatch log group, or alarms are claimed as running.

## References

- [Pull Docker images from Amazon ECR](https://docs.aws.amazon.com/AmazonECR/latest/userguide/registry_auth.html)
- [Install the CloudWatch agent on EC2](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/install-CloudWatch-Agent-on-EC2-Instance.html)
- [Send container logs to CloudWatch](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/using_awslogs.html)
- [EC2 CloudWatch alarms](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/using-cloudwatch.html)
