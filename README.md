# Terraform AWS 3-Tier Architecture

Production-style Terraform project that deploys a modular 3-tier architecture on AWS with a custom VPC, public web tier, private application tier, and private MySQL database tier.

## Architecture Overview

This project provisions:

- A custom VPC with six subnets across two Availability Zones
- Two public subnets for internet-facing components
- Two private application subnets with outbound internet access through a NAT Gateway
- Two private database subnets with no public access
- One Nginx-based EC2 instance for the web tier
- One Node.js placeholder EC2 instance for the application tier
- One Amazon RDS MySQL instance inside private database subnets

## Architecture Diagram

```text
                          Internet
                              |
                        Internet Gateway
                              |
                  +---------------------------+
                  |         Custom VPC        |
                  |        10.0.0.0/16        |
                  +---------------------------+
                     |                    |
             Public Route Table      NAT Gateway
                     |                    |
        +-----------------------+         |
        |                       |         |
 Public Subnet AZ1        Public Subnet AZ2
 10.0.1.0/24               10.0.2.0/24
        |
   Web Tier EC2
   Nginx HTTP/HTTPS
        |
   App Security Group Only
        |
 Private App Subnet AZ1     Private App Subnet AZ2
   10.0.11.0/24               10.0.12.0/24
        |
   App Tier EC2
   Node.js Placeholder
        |
   DB Security Group Only
        |
 Private DB Subnet AZ1      Private DB Subnet AZ2
   10.0.21.0/24               10.0.22.0/24
        |
     Amazon RDS MySQL
```

## Technologies Used

- Terraform v1.5+
- HashiCorp AWS Provider `6.39.0`
- Amazon VPC
- Amazon EC2
- Amazon RDS for MySQL
- Nginx
- Node.js

## Project Structure

```text
terraform-3tier/
├── main.tf
├── outputs.tf
├── provider.tf
├── terraform.tfvars
├── variables.tf
├── README.md
└── modules/
    ├── vpc/
    │   ├── main.tf
    │   ├── outputs.tf
    │   └── variables.tf
    ├── web/
    │   ├── main.tf
    │   ├── outputs.tf
    │   └── variables.tf
    ├── app/
    │   ├── main.tf
    │   ├── outputs.tf
    │   └── variables.tf
    └── db/
        ├── main.tf
        ├── outputs.tf
        └── variables.tf
```

## Prerequisites

- AWS account with permission to create VPC, EC2, NAT Gateway, Security Groups, and RDS resources
- AWS CLI installed and configured
- Terraform installed
- An understanding that NAT Gateway and RDS will incur AWS charges

## Setup Instructions

### 1. Configure AWS credentials

Run the following command and provide your AWS access details:

```bash
aws configure
```

### 2. Set the database password securely

Do not place the password in version-controlled files. Set it in your shell before running Terraform.

PowerShell:

```powershell
$env:TF_VAR_db_password = "ReplaceWithAStrongPassword123!"
```

Bash:

```bash
export TF_VAR_db_password="ReplaceWithAStrongPassword123!"
```

### 3. Initialize Terraform

```bash
terraform init
```

### 4. Review the execution plan

```bash
terraform plan
```

### 5. Apply the infrastructure

```bash
terraform apply
```

### 6. Clean up resources when finished

```bash
terraform destroy
```

### 7. Test the live deployment

Open the site in a browser:

- `http://34.201.25.229`
- `https://34.201.25.229`

PowerShell test:

```powershell
Invoke-WebRequest -UseBasicParsing http://34.201.25.229
Invoke-WebRequest -UseBasicParsing -SkipCertificateCheck https://34.201.25.229
```

Terraform outputs:

```bash
terraform output
```

Expected validation points:

- Web tier returns `200 OK`
- HTTPS works with a self-signed certificate warning
- App tier has no public IP
- RDS is not publicly accessible
- Public subnets route to the Internet Gateway
- App private subnets route to the NAT Gateway
- DB private subnets remain isolated from direct internet access

## Terraform Modules Explanation

### `modules/vpc`

Builds the networking foundation:

- VPC
- Internet Gateway
- NAT Gateway
- Public route table
- Private app route table
- Private DB route table
- Public, app, and database subnets across two AZs

### `modules/web`

Deploys the internet-facing web tier:

- EC2 instance in a public subnet
- Nginx installed using `user_data`
- Self-signed HTTPS listener for demo purposes
- Security group allowing ports 80 and 443

### `modules/app`

Deploys the private application tier:

- EC2 instance in a private subnet
- No public IP address
- Node.js placeholder application installed using `user_data`
- Security group allowing traffic only from the web tier security group

### `modules/db`

Deploys the private database tier:

- RDS MySQL instance
- DB subnet group spanning two private subnets
- Private-only accessibility
- Security group allowing MySQL access only from the app tier security group

Current account note:

- This deployment uses `db_backup_retention_period = 1` in `terraform.tfvars` because the AWS account rejected higher retention with `FreeTierRestrictionError`
- Increase this value after upgrading the AWS account plan if your environment allows it

## Security Best Practices

- No hardcoded database password in source control
- Web tier access limited to ports 80 and 443 only
- Application tier accepts traffic only from the web tier security group
- Database tier accepts traffic only from the app tier security group
- RDS is not publicly accessible
- EC2 root volumes are encrypted
- RDS storage is encrypted
- EC2 instances require IMDSv2 tokens
- Consistent tagging improves governance and cost tracking

## Outputs Explanation

After `terraform apply`, Terraform will display:

- `vpc_id`: ID of the custom VPC
- `web_public_ip`: public IP of the Nginx instance
- `web_public_dns`: public DNS name of the Nginx instance
- `web_http_url`: direct HTTP URL for browser testing
- `web_https_url`: direct HTTPS URL for browser testing
- `app_private_ip`: private IP of the application tier instance
- `rds_endpoint`: DNS endpoint of the MySQL RDS instance
- `rds_port`: port exposed by the RDS instance

## Screenshots

Add screenshots here after deployment:

- AWS VPC dashboard
- EC2 instances dashboard
- RDS dashboard
- Successful Terraform apply output
- Browser view of the web tier

## Cleanup And Cost Warning

This stack incurs AWS charges while it remains deployed. The main cost drivers are:

- NAT Gateway
- RDS MySQL instance
- EC2 instances
- Elastic IP attached to the NAT Gateway

After testing, destroy the environment to avoid unnecessary costs:

```bash
terraform destroy
```

## Future Improvements

- Add an Application Load Balancer in front of the web tier
- Replace the direct web EC2 with an Auto Scaling Group
- Terminate HTTPS with ACM on the load balancer
- Add IAM roles and Session Manager access for EC2 administration
- Introduce CI/CD using GitHub Actions or AWS CodePipeline
- Store Terraform remote state in S3 with DynamoDB locking
- Add CloudWatch monitoring, alarms, and centralized logging
