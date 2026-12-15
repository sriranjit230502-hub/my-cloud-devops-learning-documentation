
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
