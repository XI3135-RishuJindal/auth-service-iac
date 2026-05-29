# EC2 Instance — SVC-001 User Management Service
## E-commerce Platform | CloudFormation Template

### Overview

This CloudFormation stack provisions a **single, production-grade EC2 instance**
for the **User Management Service (SVC-001)** of the E-commerce Platform.

| Attribute        | Value                                      |
|------------------|--------------------------------------------|
| Service          | SVC-001 — User Management Service          |
| Technology       | Node.js / Express (per HLD)                |
| Platform         | AWS EC2 (Amazon Linux 2023)                |
| IaC Tool         | AWS CloudFormation                         |
| Project ID       | d1cdda61-54a8-4064-9282-f98159a67d66       |
| ManagedBy        | ace                                        |

---

### Architecture Decisions (aligned with HLD)

| Decision | Detail |
|----------|--------|
| **Network** | New VPC (10.0.0.0/16), EC2 in **private subnet**, NAT Gateway for outbound |
| **Access** | AWS SSM Session Manager — no port 22 required |
| **Encryption** | EBS root volume encrypted with dedicated KMS key (auto-rotation enabled) |
| **IAM** | Least-privilege role: SSM + CloudWatch Agent + Secrets Manager (scoped to `ecommerce/svc001/*`) |
| **Logging** | CloudWatch Agent ships `/var/log/messages`, `/var/log/secure`, and `/opt/app/logs/*.log` |
| **Monitoring** | CloudWatch Alarms for CPU > 80%, Memory > 85%, and EC2 Status Check failures |
| **Secrets** | Retrieved from AWS Secrets Manager at `ecommerce/svc001/*` — never hardcoded |
| **AMI** | Latest Amazon Linux 2023 resolved dynamically from SSM Parameter Store |

---

### Files

```
ec2-instance.yaml   # Main CloudFormation template
deploy.sh           # Helper deployment script
README.md           # This file
```

---

### Prerequisites

- AWS CLI v2 configured with appropriate credentials
- IAM permissions: `cloudformation:*`, `ec2:*`, `iam:*`, `kms:*`, `logs:*`, `ssm:*`

---

### Quick Deploy

```bash
# Development (default)
chmod +x deploy.sh
./deploy.sh dev

# Staging
./deploy.sh staging

# Production
./deploy.sh prod
```

---

### Parameters

| Parameter          | Default                        | Description                                      |
|--------------------|--------------------------------|--------------------------------------------------|
| `Environment`      | `dev`                          | `dev`, `staging`, or `prod`                      |
| `InstanceType`     | `t3.small`                     | EC2 instance type                                |
| `AmiId`            | Latest AL2023 (SSM)            | Auto-resolved; override to pin a specific AMI    |
| `VpcCidr`          | `10.0.0.0/16`                  | VPC CIDR block                                   |
| `PublicSubnetCidr` | `10.0.1.0/24`                  | Public subnet (NAT GW / LB)                      |
| `PrivateSubnetCidr`| `10.0.2.0/24`                  | Private subnet (EC2 placement)                   |
| `KeyPairName`      | *(empty — SSM only)*           | Optional EC2 Key Pair for SSH                    |
| `AllowedSshCidr`   | *(empty — SSH disabled)*       | CIDR for SSH ingress (requires `KeyPairName`)    |

---

### Connecting to the Instance

```bash
# SSM Session Manager (recommended — no SSH key, no open port 22)
aws ssm start-session --target <InstanceId> --region us-east-1

# Or use the output from deploy.sh which prints the exact command
```

---

### Outputs

| Output Key          | Description                                      |
|---------------------|--------------------------------------------------|
| `InstanceId`        | EC2 Instance ID                                  |
| `InstancePrivateIp` | Private IP address                               |
| `VpcId`             | VPC ID                                           |
| `PrivateSubnetId`   | Private subnet ID                                |
| `PublicSubnetId`    | Public subnet ID                                 |
| `SecurityGroupId`   | Security Group ID                                |
| `Ec2RoleArn`        | IAM Role ARN                                     |
| `EbsKmsKeyArn`      | KMS Key ARN for EBS encryption                   |
| `AppLogGroupName`   | CloudWatch Log Group for application logs        |
| `SsmConnectCommand` | Ready-to-run SSM connect command                 |

---

### Security Baseline Applied

- ✅ EBS encryption at rest (KMS, auto-rotation)
- ✅ No public IP on EC2 instance
- ✅ Security group: deny-all ingress by default
- ✅ SSH disabled by default (SSM Session Manager used)
- ✅ Least-privilege IAM role (no `*` actions on `*` resources)
- ✅ Secrets via AWS Secrets Manager (never hardcoded)
- ✅ VPC Flow Logs enabled
- ✅ CloudWatch Agent: system + application log shipping
- ✅ CloudWatch Alarms: CPU, Memory, Status Check
- ✅ `cfn-signal` creation policy — stack rolls back on bootstrap failure