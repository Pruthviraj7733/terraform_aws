# Terraform — AWS EC2 Instance Provisioning

## 1. Objective
Provision, manage and destroy an Amazon EC2 instance using Terraform and the AWS provider. This beginner lab teaches IaC, HCL, providers, resources, state and the Terraform execution workflow.

## 2. Theory
**Infrastructure as Code (IaC)** means managing infrastructure through version-controlled configuration rather than manual console operations.
**Terraform** is a declarative IaC tool developed by HashiCorp. It compares desired configuration with managed infrastructure and plans changes.
**Amazon EC2 (Elastic Compute Cloud)** provides virtual servers in AWS. An AMI supplies the operating system and initial image; an instance type defines compute and memory capacity.

### Why and when?
Use Terraform for repeatable deployments, consistent environments, change review, dependency management and automation. EC2 is useful for application servers, build agents and workloads requiring operating-system control.

## 3. Architecture and flow
```mermaid
flowchart TD
 A[main.tf - desired configuration] --> B[Terraform Core]
 B <--> C[Local Terraform state]
 B --> D[AWS provider plugin]
 D --> E[AWS EC2 API]
 E --> F[EC2 instance in ap-south-1]
```
Terraform initializes the provider, reads configuration and state, refreshes managed resource information during planning, calculates changes, executes approved operations through AWS APIs and records resource mappings in state.

## 4. Prerequisites
- Terraform installed and available in PATH.
- AWS CLI installed and authenticated using an authorized identity.
- IAM permissions for EC2 creation, tagging, describing and termination and relevant supporting API calls.
- A valid, accessible AMI in Mumbai and a default VPC/subnet available for this minimal configuration.
- Review EC2 and EBS pricing before applying. A t3.micro is not guaranteed to be free; storage, public IPv4 and other usage may incur charges.

```powershell
terraform version
aws --version
aws sts get-caller-identity
```
Never commit credentials or share identity output unnecessarily.

## 5. Actual configuration
Source: [main.tf](main.tf).

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

resource "aws_instance" "my_ec2_instance" {
  ami           = "ami-02254f23edf01d2b6" # Replace with a valid AMI ID for your region
  instance_type = "t3.micro"

  tags = {
    Name = "MyWebServer"
  }
}
```

| Syntax | Meaning |
| --- | --- |
| terraform | Terraform-level settings |
| required_providers | Declares provider dependencies |
| aws | Local provider name |
| source | Registry provider address |
| version | Exact provider version constraint |
| provider "aws" | Configures AWS provider |
| region | AWS region, Mumbai |
| resource | Declares managed infrastructure |
| aws_instance | EC2 resource type |
| my_ec2_instance | Terraform logical name |
| ami | Regional Amazon Machine Image identifier |
| instance_type | Compute instance size |
| tags | Map of AWS metadata |
| Name | AWS console display tag |

Resource address: `aws_instance.my_ec2_instance`. The logical name is not the AWS instance ID or Name tag. HCL uses blocks, labels, arguments and expressions. The configuration does not explicitly specify a subnet, security group, SSH key, or public IP; networking follows applicable AWS/provider defaults. It does not install a web application.

## 6. Practical workflow (PowerShell)
From the repository root:
```powershell
cd aws-ec2
terraform init
terraform fmt
terraform validate
terraform plan -out=ftplan
terraform show ftplan
terraform apply ftplan
```

| Command / flag | Meaning |
| --- | --- |
| init | Initialize backend and install providers/modules |
| fmt | Canonically format HCL; no output if no changes |
| validate | Check configuration syntax and internal consistency |
| plan | Preview proposed changes |
| -out=ftplan | Save a binary execution plan |
| show ftplan | Review the saved plan |
| apply ftplan | Execute the exact saved plan without another approval prompt |
| apply -auto-approve | Generate and apply a new plan without interactive approval; avoid for unreviewed production changes |

Expected initial plan for an empty state: 1 to add, 0 to change, 0 to destroy, assuming valid prerequisites. A successful apply should report one resource added. These are expected results, not verified lab execution.

Plan symbols: + create, ~ update, - destroy, -/+ destroy then replace, +/- create replacement first, <= read data source.

## 7. Verification
```powershell
terraform state list
terraform plan
aws ec2 describe-instances --region ap-south-1 --filters "Name=tag:Name,Values=MyWebServer" "Name=instance-state-name,Values=pending,running,stopping,stopped" --query "Reservations[].Instances[].{ID:InstanceId,State:State.Name,Type:InstanceType}" --output table
```
Expected state address: aws_instance.my_ec2_instance. A subsequent plan should report no changes if configuration and infrastructure match. Check the instance in the EC2 console in Mumbai. A Name tag is not unique, so compare instance IDs if multiple matches appear.

## 8. State and Git
Terraform state maps resource addresses to actual infrastructure and stores attributes. This lab uses the default local backend. Keep state and saved plans private.
- Commit main.tf, README.md and .terraform.lock.hcl (provider selection and checksums).
- Exclude .terraform/, *.tfstate, *.tfstate.*, ftplan, tfplan and *.tfplan.
- The current repository has a tracked tfplan file; ignoring it alone will not untrack it. From the root, add tfplan to .gitignore, then run git rm --cached -- aws-ec2/tfplan and commit the change. If secrets were exposed, rotate them and assess history remediation; deleting the current file does not erase history.
- Use an encrypted, access-controlled remote backend with locking in team environments.

## 9. Troubleshooting
| Issue | Investigation / resolution |
| --- | --- |
| No valid credential sources | Check AWS authentication and selected profile; use approved credentials |
| UnauthorizedOperation | Check IAM permissions, SCPs and permission boundaries |
| InvalidAMIID.NotFound | Verify AMI exists and is accessible in ap-south-1 |
| No default VPC | Explicitly configure an appropriate VPC subnet and security group |
| Provider initialization error | Check network, provider version and run terraform init |
| Saved plan is stale | Generate and review a fresh plan |
| fmt prints nothing | Normal when no files need formatting |
| version/init print nothing in PowerShell | Check and clear leaked COMP_LINE and COMP_POINT completion environment variables |
| AWS CLI stops at More | Press q or use --no-cli-pager |

## 10. Production recommendations
Use explicit networking, least-privilege security groups and IAM roles, encrypted EBS, IMDSv2, approved AMIs, variables, standardized tags, remote state and locking, CI/CD plan approval and monitoring. Do not expose SSH to the internet unnecessarily. These are recommended improvements, not features implemented by this lab.

## 11. Cleanup
Review the destruction plan before approving:
```powershell
terraform plan -destroy -out=ftplan
terraform show ftplan
terraform apply ftplan
terraform state list
```
Alternatively use terraform destroy and approve interactively. Verify termination in AWS and check for remaining chargeable resources. Never delete state as a substitute for destroying infrastructure.

## 12. Independent assignment
Parameterize region, AMI, instance type and Name tag using variables; add an instance ID output; validate and review the plan before applying. Clean up afterward.

## 13. Interview questions
**What is a provider?** A plugin that implements Terraform interactions with an external API.

**What is the difference between plan and apply?** Plan previews changes; apply executes approved changes and updates state.

**Why commit the lock file?** It records selected provider versions and checksums for reproducible initialization.

**What if someone modifies EC2 manually?** A normal plan refreshes resource information and may propose changes to reconcile drift with configuration.

**Does deleting state terminate EC2?** No. It removes Terraform's tracking information, potentially leaving unmanaged infrastructure.

**How would you make this production-ready?** Explicit private networking, IAM roles, secure instance settings, remote state with locking, reusable modules and reviewed CI/CD plans.

## 14. Official references
- [Terraform documentation](https://developer.hashicorp.com/terraform/docs)
- [AWS provider EC2 resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/instance)
- [Amazon EC2 documentation](https://docs.aws.amazon.com/ec2/)
- [EC2 pricing](https://aws.amazon.com/ec2/pricing/)
