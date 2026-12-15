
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

> Confirm that the identity corresponds to the intended IAM user and the region is `ap-south-2`.

## 4. Create an IAM User for Terraform

1. Open AWS Console → IAM → Users → Create user.

2. Enter `Terraform` as the username.


3. Select **Attach policies directly** and attach `AdministratorAccess` as specified for this lab.


4. Create the user.


5. Open the user's **Security credentials** tab.


6. Create an access key for command-line usage.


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

### Enable Versioning

```bash
aws s3api put-bucket-versioning \
--bucket YOUR-UNIQUE-BUCKET-NAME \
--versioning-configuration Status=Enabled
```

### Block Public Access

```bash
aws s3api put-public-access-block \
--bucket YOUR-UNIQUE-BUCKET-NAME \
--public-access-block-configuration \
BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
```

### Verify the Bucket

```bash
aws s3api head-bucket --bucket YOUR-UNIQUE-BUCKET-NAME
```

## 7. Configure the Terraform Backend

Navigate to the project directory:

```bash
cd /opt/terraform-ecs
```

Open the backend configuration:

```bash
nano backend.tf
```

- Update the S3 backend configuration to use the created bucket and desired region, _here_ `ap-south-2`. Preserve the existing state key and other required settings.

- '_Save and close_' the file.

**Note:** Ensure that the backend configuration matches the actual bucket name. The S3 backend bucket must exist before initialization.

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

- Terraform initializes the working directory, downloads the required providers, and configures the backend.

## 10. Validate the Configuration

```bash
terraform validate
```

- Confirm that the configuration passes validation before proceeding.

## 11. Review the Execution Plan

```bash
terraform plan
```

- Review the proposed resources, configuration changes, and potential AWS costs.

## 12. Deploy the Infrastructure

```bash
terraform apply
```

> Review the execution plan and type `yes` when prompted to approve deployment.

- Terraform provisions the AWS resources defined in the configuration, including ECS and Fargate components.

## 13. Verify the Deployment

Display Terraform outputs:

```bash
terraform output
```

> Verify the deployment in the AWS Console, including: ECS cluster, ECS service, Running tasks, Networking, and Application access where configured

## 14. Destroy the Infrastructure

After completing the lab, remove the Terraform-managed resources that are no longer required.

```bash
terraform destroy
```

> _Review the proposed deletions and type `yes` to confirm. Verify that no unwanted billable resources remain in AWS._

**Note:** The S3 state bucket may remain after destruction. Delete it only when the state is no longer needed and any required state backup has been retained.

## Important Notes

> - AWS region: `ap-south-2` (Hyderabad).
> - Keep AWS access keys and secret keys confidential.
> - Use a globally unique S3 bucket name.
> - Review the Terraform plan before applying changes.
> - ECS Fargate tasks, load balancers, NAT gateways, and other resources may incur charges while provisioned.
> - Confirm that cleanup is complete after destroying the lab infrastructure.
