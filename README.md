# AWS EKS Platform with Terraform

A hands-on lab that provisions an Amazon EKS cluster with Terraform and checks every change with GitHub Actions. It is built for learning and demonstration, not production.

## What it creates

- A VPC with 2 public and 2 private subnets across `us-east-1a` and `us-east-1b`
- One NAT gateway
- An EKS cluster (Kubernetes 1.36) with one Spot `t3.medium` node (Amazon Linux 2023) in the private subnets
- IAM roles for the cluster and nodes
- A KMS key for Kubernetes secrets, control plane logs (7-day retention) and a locked-down default security group
- Remote Terraform state in S3 with versioning, encryption and locking

## CI checks

On each push to `main`, GitHub Actions runs:

`terraform fmt` > `init` > `validate` > `plan` > Checkov

It signs in to AWS through OIDC, so no AWS access keys are stored in GitHub. The role is limited to the `main` branch of this repository, with read-only access plus write access to the state lock file. The workflow never runs `apply`.

## Security findings

The first Checkov run had 29 passed and 9 failed checks. The next run passed after the changes below.

| Check | Finding | Action |
|---|---|---|
| CKV_AWS_37 | Control plane logging off | Fixed: all 5 log types on |
| CKV_AWS_58 | Secrets not encrypted with KMS | Fixed: KMS key with rotation |
| CKV2_AWS_12 | Default security group open | Fixed: all rules removed |
| CKV_AWS_130 (2 subnets) | Public IPs assigned by default | Fixed: turned off |
| CKV_AWS_39 | Public API endpoint on | Skipped: needed from a laptop, limited to one IP |
| CKV2_AWS_11 | No VPC flow logs | Skipped: deferred to control lab cost |
| CKV_AWS_339 | Kubernetes version not recognized | Skipped: 1.36 is in standard support |
| CKV2_AWS_19 | Elastic IP not attached to EC2 | Skipped: attached to the NAT gateway |

The new log group also skips CKV_AWS_158 (default encryption is enough for a lab) and CKV_AWS_338 (short retention).

## Deployment status

On December 25, 2026 the base configuration was applied (23 resources), an NGINX test page returned HTTP 200, and everything was destroyed.

The security fixes above were added afterward. They pass `plan` and Checkov but have **not yet been applied**.

## How to run

You need Terraform 1.11 or later, AWS CLI, kubectl and an AWS account. Change the bucket name in `backend.tf` to your own.

```bash
cp terraform.tfvars.example terraform.tfvars   # set your public IP with /32
terraform init
terraform plan -out=tfplan
terraform apply tfplan
aws eks update-kubeconfig --name eks --region us-east-1
kubectl get nodes
```

Destroy when finished. The EKS control plane and NAT gateway bill by the hour.

```bash
terraform destroy
```

## Limits and next steps

- A single NAT gateway and a single Spot node give no high availability.
- Apply the security fixes and confirm the cluster still works.
- Add VPC flow logs.
- Deploy an application with Argo CD.

## Credit

Based on [project-48-terraform-aws-eks](https://github.com/DevCloudNinjas/DevOps-Projects/tree/master/project-48-terraform-aws-eks) from DevCloudNinjas. The sample Kubernetes YAML files and the runbook in `docs/` come from the original project and may not match the settings above.
