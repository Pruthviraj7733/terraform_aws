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