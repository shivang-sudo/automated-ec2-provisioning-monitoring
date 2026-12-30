
# Networking Module
module "networking" {
  source = "./modules/networking"

  project_name = var.project_name
}

# EC2 Module
module "ec2" {
  source = "./modules/ec2"

  project_name      = var.project_name
  subnet_id         = module.networking.public_subnet_id
  security_group_id = module.networking.security_group_id

  instance_type = var.instance_type

  user_data = file("${path.module}/scripts/user-data.sh")
}

# CloudWatch Monitoring Module
module "monitoring" {
  source = "./modules/monitoring"

  project_name       = var.project_name
  instance_id        = module.ec2.instance_id
  notification_email = var.notification_email
  aws_region         = var.aws_region
}
