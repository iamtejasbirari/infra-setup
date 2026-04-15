# Jenkins Infrastructure Setup using Terraform (AWS)
## Overview
This setup provisions a fully automated Jenkins server on AWS using Terraform. It includes:
- Custom VPC networking
- Secure EC2 instance
- Automated Jenkins installation
- Plugin provisioning
- Admin user creation
- Docker setup
- Zero manual UI configuration


# 1. Infrastructure Provisioning (Terraform)
- Provider Configuration
- Networking Setup - VPC, Subnet, IGW, Route Table
- Security Group - configured inbound rule 
- EC2 Instance - used userdata.script for full automation of jenkins setup
- Elastic IP - attached to EC2 


# 2. Installation (User Data Script)
- System update
- Installed Java(OpenJDK 21), wget, curl, gnupg
- Installed Jenkins
- Disabled Setup Wizard
- Installed Plugins 
- Admin User Creation
- Jenkins Startup
- Docker Setup 