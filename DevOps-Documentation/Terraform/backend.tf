
terraform {
  backend "s3" {
    bucket  = "demo-terraform-state-web-08"
    key     = "demo.tfstate"
    region  = "ap-south-2"
    encrypt = true
  }
}
