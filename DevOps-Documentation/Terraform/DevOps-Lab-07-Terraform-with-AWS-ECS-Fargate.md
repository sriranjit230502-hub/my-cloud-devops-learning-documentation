
# Terraform with AWS ECS Fargate

## 1. Extract the Terraform Project

Navigate to the Downloads directory and extract the project archive.

```bash
cd ~/Downloads
sudo unzip terraform-ecs.zip
sudo mv terraform-ecs /opt/terraform-ecs
cd /opt/terraform-ecs
```

- Update the package lists and upgrade installed packages:

```bash
sudo apt update && sudo apt upgrade -y
```

_Verify that the following files exist: `backend.tf`, `main.tf`, `outputs.tf`, `terraform.tfvars` & `variables.tf`_

<img width="916" height="302" alt="Terraform-01" src="https://github.com/user-attachments/assets/24121f69-d863-4b10-ae4e-0af002333b4a" />

### Update Packages and Install Required Utilities

Install the required utilities if they are not already installed:

```bash
sudo apt install -y unzip curl gnupg wget
```

## 2. Install AWS CLI v2

**Check whether AWS CLI is installed:**

```bash
aws --version
```
<img width="708" height="112" alt="Terraform-10" src="https://github.com/user-attachments/assets/b1a1d2de-20bb-4cf7-9914-d6354ae1e2cd" />

* If it is not installed, download and install AWS CLI v2.

```bash
cd ~/Downloads
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o awscliv2.zip
unzip awscliv2.zip
sudo ./aws/install
```

Verify the installation:

```bash
aws --version
```

## 3. Configure AWS CLI

**Configure the credentials for the Terraform IAM user:**

```bash
aws configure
```

Enter the access key and secret key, then set:

- Default region: `ap-south-2`
- Default output format: `json`

Verify the configuration:

```bash
aws sts get-caller-identity
aws configure get region
```
<img width="808" height="461" alt="Terraform-09" src="https://github.com/user-attachments/assets/e8b11008-5096-491d-80c1-f28d1b6caf21" />

> Confirm that the identity corresponds to the intended IAM user and the region is `ap-south-2`.

## 4. Create an IAM User for Terraform

1. Open AWS Console → IAM → Users → Create user.

2. Enter `Terraform` as the username.

<img width="969" height="451" alt="Terraform-02" src="https://github.com/user-attachments/assets/c7b87004-980c-4ac8-875d-e54cc301b30a" />

3. Select **Attach policies directly** and attach `AdministratorAccess` as specified for this lab.

<img width="955" height="519" alt="Terraform-03" src="https://github.com/user-attachments/assets/2b8cc3b9-86d2-42a5-928c-40fe66cec4dd" />

4. Create the user.

<img width="969" height="615" alt="Terraform-04" src="https://github.com/user-attachments/assets/c728e4f0-3017-4499-82f1-d9b8d5a54011" />

5. Open the user's **Security credentials** tab.

<img width="818" height="575" alt="Terraform-05" src="https://github.com/user-attachments/assets/e75fc02a-f23a-4f88-81be-41d5f7483fa4" />

6. Create an access key for command-line usage.

<img width="703" height="793" alt="Terraform-06" src="https://github.com/user-attachments/assets/88368819-913a-4a30-9869-3dcf628738fd" />

<img width="707" height="341" alt="Terraform-07" src="https://github.com/user-attachments/assets/f8a2699a-69b8-4507-b53a-b85259fae434" />

<img width="829" height="593" alt="Terraform-08" src="https://github.com/user-attachments/assets/391d8fb3-35f9-4cf6-9a5a-21eb2ced06e0" />

7. Store the access key and secret key securely.

> **Note:** `AdministratorAccess` grants extensive permissions. Use least-privilege permissions for production workloads.

## 5. Install Terraform

### Register the Official HashiCorp Signing Key

```bash
wget -O- https://apt.releases.hashicorp.com/gpg | gpg --dearmor | sudo tee /usr/share/keyrings/hashicorp-archive-keyring.gpg > /dev/null
```

### Add the HashiCorp Repository

```bash
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(. /etc/os-release && echo "$VERSION_CODENAME") main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
```

### Install Terraform

Update package lists & Install Terraform:

```bash
sudo apt update

sudo apt install -y terraform
```

Verify the installation:

```bash
terraform version
```
<img width="642" height="167" alt="Terraform-11" src="https://github.com/user-attachments/assets/dc6eec65-3671-40b8-8239-00e2461012a8" />

## 6. Create the S3 State Bucket

* Choose a globally unique S3 bucket name. 

> _Replace `YOUR-UNIQUE-BUCKET-NAME` in all commands with the same available name._

### Create the Bucket

Create the bucket in `ap-south-2`:

```bash
aws s3api create-bucket \
--bucket YOUR-UNIQUE-BUCKET-NAME \
--region ap-south-2 \
--create-bucket-configuration LocationConstraint=ap-south-2
```
<img width="668" height="167" alt="Terraform-12" src="https://github.com/user-attachments/assets/5dc02202-2b97-48b0-afb1-86d49c5695a8" />

### Enable Versioning

```bash
aws s3api put-bucket-versioning \
--bucket YOUR-UNIQUE-BUCKET-NAME \
--versioning-configuration Status=Enabled
```
<img width="716" height="67" alt="Terraform-13" src="https://github.com/user-attachments/assets/a9d88178-000a-480a-afe3-2494f41ebf5d" />

### Block Public Access

```bash
aws s3api put-public-access-block \
--bucket YOUR-UNIQUE-BUCKET-NAME \
--public-access-block-configuration \
BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
```
<img width="868" height="85" alt="Terraform-14" src="https://github.com/user-attachments/assets/bc7cbe27-a0b2-44ad-9b54-be22ed4f24e4" />

### Verify the Bucket

```bash
aws s3api head-bucket --bucket YOUR-UNIQUE-BUCKET-NAME
```
<img width="723" height="204" alt="Terraform-15" src="https://github.com/user-attachments/assets/7715451b-1bb2-443b-bcb0-76b4b1662635" />

## 7. Configure the Terraform Backend

- Navigate to the project directory:

```bash
cd /opt/terraform-ecs
```
- Open the backend configuration:

```bash
nano backend.tf
```
<img width="562" height="53" alt="Terraform-17" src="https://github.com/user-attachments/assets/c31cf96b-5cc8-4bbf-a724-4997896556ee" />

- Update the S3 backend configuration to use the created bucket and desired region, _here_ `ap-south-2`. Preserve the existing state key and other required settings.

<img width="436" height="255" alt="Terraform-16" src="https://github.com/user-attachments/assets/6d4f04da-ee98-4aa1-9278-3d2594fa300f" />

- '_Save and close_' the file.

> **Note:** _Ensure that the backend configuration matches the actual bucket name. The S3 backend bucket must exist before initialization._

## 8. Review Terraform Configuration

Inspect the project files:

```bash
cat backend.tf
cat main.tf
cat variables.tf
cat terraform.tfvars
cat outputs.tf
```
**backend.tf**

```hcl

terraform {
  backend "s3" {
    bucket  = "demo-terraform-state-web-08"
    key     = "demo.tfstate"
    region  = "ap-south-2"
    encrypt = true
  }
}
```
**main.tf**

```hcl

provider "aws" {
  region = var.aws_region
}

# --------------------------------------------------
# VPC
# --------------------------------------------------

resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr

  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "main-vpc"
  }
}

# --------------------------------------------------
# Subnets
# --------------------------------------------------

resource "aws_subnet" "main" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.main_subnet_cidr
  availability_zone       = var.main_availability_zone
  map_public_ip_on_launch = true

  tags = {
    Name = "main-subnet"
  }
}

resource "aws_subnet" "secondary" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.secondary_subnet_cidr
  availability_zone       = var.secondary_availability_zone
  map_public_ip_on_launch = true

  tags = {
    Name = "secondary-subnet"
  }
}

# --------------------------------------------------
# Internet Gateway
# --------------------------------------------------

resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "main-gateway"
  }
}

# --------------------------------------------------
# Route Table
# --------------------------------------------------

resource "aws_route_table" "main" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }

  tags = {
    Name = "main-route-table"
  }
}

# --------------------------------------------------
# Route Table Associations
# --------------------------------------------------

resource "aws_route_table_association" "main" {
  subnet_id      = aws_subnet.main.id
  route_table_id = aws_route_table.main.id
}

resource "aws_route_table_association" "secondary" {
  subnet_id      = aws_subnet.secondary.id
  route_table_id = aws_route_table.main.id
}

# --------------------------------------------------
# ECS Cluster
# --------------------------------------------------

resource "aws_ecs_cluster" "main" {
  name = "main-ecs-cluster"
}

# --------------------------------------------------
# ECS Task Execution IAM Role
# --------------------------------------------------

resource "aws_iam_role" "ecs_task_execution" {
  name = "ecsTaskExecutionRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution_policy" {
  role       = aws_iam_role.ecs_task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# --------------------------------------------------
# CloudWatch Log Group
# --------------------------------------------------

resource "aws_cloudwatch_log_group" "nginx" {
  name              = "/ecs/nginx"
  retention_in_days = 30

  tags = {
    Name = "nginx-logs"
  }
}

# --------------------------------------------------
# Security Group - Load Balancer
# --------------------------------------------------

resource "aws_security_group" "lb" {
  name        = "lb-sg"
  description = "Allow HTTP traffic to ALB"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "lb-sg"
  }
}

# --------------------------------------------------
# Security Group - ECS Service
# --------------------------------------------------

resource "aws_security_group" "ecs_service" {
  name        = "ecs-service-sg"
  description = "Allow traffic from ALB to ECS Service"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "Allow traffic from ALB"
    from_port       = var.container_port
    to_port         = var.container_port
    protocol        = "tcp"
    security_groups = [aws_security_group.lb.id]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "ecs-service-sg"
  }
}

# --------------------------------------------------
# Application Load Balancer
# --------------------------------------------------

resource "aws_lb" "main" {
  name               = "nginx-lb"
  internal           = false
  load_balancer_type = "application"

  security_groups = [
    aws_security_group.lb.id
  ]

  subnets = [
    aws_subnet.main.id,
    aws_subnet.secondary.id
  ]

  depends_on = [
    aws_internet_gateway.gw
  ]

  tags = {
    Name = "nginx-lb"
  }
}

# --------------------------------------------------
# ALB Target Group
# --------------------------------------------------

resource "aws_lb_target_group" "main" {
  name            = "nginx-tg"
  port            = var.container_port
  protocol        = "HTTP"
  target_type     = "ip"
  ip_address_type = "ipv4"

  vpc_id = aws_vpc.main.id

  health_check {
    enabled             = true
    path                = "/"
    protocol            = "HTTP"
    port                = "traffic-port"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200-399"
  }

  tags = {
    Name = "nginx-tg"
  }
}

# --------------------------------------------------
# ALB Listener
# --------------------------------------------------

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn

  port     = 80
  protocol = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.main.arn
  }
}

# --------------------------------------------------
# ECS Task Definition
# --------------------------------------------------

resource "aws_ecs_task_definition" "nginx" {
  family                   = "nginx"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]

  cpu    = var.task_cpu
  memory = var.task_memory

  execution_role_arn = aws_iam_role.ecs_task_execution.arn

  container_definitions = jsonencode([
    {
      name      = "nginx"
      image     = var.container_image
      essential = true

      portMappings = [
        {
          containerPort = var.container_port
          hostPort      = var.container_port
          protocol      = "tcp"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"

        options = {
          awslogs-group         = aws_cloudwatch_log_group.nginx.name
          awslogs-region        = var.aws_region
          awslogs-stream-prefix = "nginx"
        }
      }
    }
  ])

  depends_on = [
    aws_cloudwatch_log_group.nginx
  ]

  tags = {
    Name = "nginx-task-definition"
  }
}

# --------------------------------------------------
# ECS Service
# --------------------------------------------------

resource "aws_ecs_service" "main" {
  name            = "nginx-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.nginx.arn

  launch_type   = "FARGATE"
  desired_count = var.desired_count

  network_configuration {
    subnets = [
      aws_subnet.main.id,
      aws_subnet.secondary.id
    ]

    security_groups = [
      aws_security_group.ecs_service.id
    ]

    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.main.arn
    container_name   = "nginx"
    container_port   = var.container_port
  }

  depends_on = [
    aws_lb_listener.http
  ]

  tags = {
    Name = "nginx-service"
  }
}
```
**variables.tf**

```hcl

variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "main_subnet_cidr" {
  description = "CIDR block for the main subnet"
  type        = string
}

variable "secondary_subnet_cidr" {
  description = "CIDR block for the secondary subnet"
  type        = string
}

variable "main_availability_zone" {
  description = "Availability zone for the main subnet"
  type        = string
}

variable "secondary_availability_zone" {
  description = "Availability zone for the secondary subnet"
  type        = string
}

variable "container_image" {
  description = "Container image to run in the ECS task"
  type        = string
}

variable "container_port" {
  description = "Port the container listens on"
  type        = number
}

variable "task_cpu" {
  description = "Fargate task CPU units"
  type        = string
}

variable "task_memory" {
  description = "Fargate task memory (MiB)"
  type        = string
}

variable "desired_count" {
  description = "Number of ECS tasks to run"
  type        = number
}
```
**terraform.tfvars**

```hcl

aws_region                  = "ap-south-2"
vpc_cidr                    = "10.0.0.0/16"
main_subnet_cidr            = "10.0.1.0/24"
secondary_subnet_cidr       = "10.0.2.0/24"
main_availability_zone      = "ap-south-2a"
secondary_availability_zone = "ap-south-2b"
container_image             = "nginx"
container_port              = 80
task_cpu                    = "256"
task_memory                 = "512"
desired_count               = 1
```
**outputs.tf**

```hcl

output "lb_dns_name" {
  description = "The DNS name of the load balancer"
  value       = aws_lb.main.dns_name
}
```

> Check the AWS provider region, resource settings, variable values, and networking configuration. Confirm that the resources are intended for `ap-south-2`.

## 9. Initialize Terraform

Navigate to the project directory:

```bash
cd /opt/terraform-ecs
```

Initialize Terraform:

```bash
terraform init
```
<img width="847" height="576" alt="Terraform-18" src="https://github.com/user-attachments/assets/5954c789-d6fc-4717-8eef-4c21b7bda785" />

- Terraform initializes the working directory, downloads the required providers, and configures the backend.

## 10. Validate the Configuration

```bash
terraform validate
```
<img width="576" height="50" alt="Terraform-19" src="https://github.com/user-attachments/assets/b8ad064e-3baa-4830-bc32-241677d822ac" />

- Confirm that the configuration passes validation before proceeding.

## 11. Review the Execution Plan

```bash
terraform plan
```
<img width="962" height="1050" alt="Terraform-20" src="https://github.com/user-attachments/assets/8c1eb5f2-d7d1-49df-bcbf-41f6405a2e4e" />

<img width="962" height="1050" alt="Terraform-21" src="https://github.com/user-attachments/assets/7e399b60-a414-43b8-aac2-21a566c9876f" />

<img width="962" height="1050" alt="Terraform-22" src="https://github.com/user-attachments/assets/39c308db-bb12-469c-9ad8-5d9896463145" />

<img width="962" height="1050" alt="Terraform-23" src="https://github.com/user-attachments/assets/e0ad1f13-174c-4808-9819-bcdc2603a945" />

<img width="962" height="1050" alt="Terraform-24" src="https://github.com/user-attachments/assets/46e51c34-8792-46a3-b80d-2f40e4268e3c" />

<img width="962" height="1050" alt="Terraform-25" src="https://github.com/user-attachments/assets/155df36b-d1d4-428f-8d49-8c50324cbd32" />

<img width="962" height="1050" alt="Terraform-26" src="https://github.com/user-attachments/assets/97be2bcb-f3a6-4105-b43b-d605dd9799b5" />

<img width="962" height="1050" alt="Terraform-27" src="https://github.com/user-attachments/assets/f9b34401-f16f-4718-96ef-fce9a9817460" />

<img width="962" height="1050" alt="Terraform-28" src="https://github.com/user-attachments/assets/6b682e63-a23a-47b5-9a17-13130a140e1e" />

<img width="962" height="1050" alt="Terraform-29" src="https://github.com/user-attachments/assets/be6f44fb-e677-42fc-91a7-16899b192354" />

<img width="962" height="1050" alt="Terraform-30" src="https://github.com/user-attachments/assets/73f13f3c-580a-45d8-b224-3ff5a45c7f6e" />

<img width="960" height="761" alt="Terraform-31" src="https://github.com/user-attachments/assets/fefece71-336a-46af-bdcb-29ff0e9aace5" />

- Review the proposed resources, configuration changes, and potential AWS costs.

## 12. Deploy the Infrastructure

```bash
terraform apply
```
<img width="921" height="592" alt="Terraform-32" src="https://github.com/user-attachments/assets/e3187ddd-91ad-4656-8542-f2004d60d8e5" />

<img width="962" height="1050" alt="Terraform-33" src="https://github.com/user-attachments/assets/8f8eefda-d986-434b-8451-58a82ad5774c" />

<img width="994" height="605" alt="Terraform-34" src="https://github.com/user-attachments/assets/c04ee5a2-b856-47e4-a1d4-6a1c71c2258c" />

> Review the execution plan and type `yes` when prompted to approve deployment.

- Terraform provisions the AWS resources defined in the configuration, including ECS and Fargate components.

## 13. Verify the Deployment

Display Terraform outputs:

```bash
terraform output
```
<img width="598" height="83" alt="Terraform-35" src="https://github.com/user-attachments/assets/dbc6ea58-5759-4381-b759-9f75c598c3fe" />

> Verify the deployment in the AWS Console, including: ECS cluster, ECS service, Running tasks, Networking, and Application access where configured

## 14. Destroy the Infrastructure

After completing the lab, remove the Terraform-managed resources that are no longer required.

```bash
terraform destroy
```
<img width="1000" height="1050" alt="Terraform-36" src="https://github.com/user-attachments/assets/53492bfd-83a0-4350-b20d-92ecc2d7ef68" />

> _Review the proposed deletions and type `yes` to confirm. Verify that no unwanted billable resources remain in AWS._

<img width="1000" height="1050" alt="Terraform-37" src="https://github.com/user-attachments/assets/391850bc-c353-4b3b-9f55-3d1f6507d97a" />

**Note:** The S3 state bucket may remain after destruction. Delete it only when the state is no longer needed and any required state backup has been retained.

## Important Notes

> - AWS region: `ap-south-2` (Hyderabad).
> - Keep AWS access keys and secret keys confidential.
> - Use a globally unique S3 bucket name.
> - Review the Terraform plan before applying changes.
> - ECS Fargate tasks, load balancers, NAT gateways, and other resources may incur charges while provisioned.
> - Confirm that cleanup is complete after destroying the lab infrastructure.
