variable "project" {
  description = "Nom du projet, utilise dans les noms et le chemin du secret"
  type        = string
  default     = "novasphere"
}

variable "environment" {
  description = "Environnement cible"
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment doit valoir dev ou prod."
  }
}

variable "vpc_id" {
  description = "VPC dans lequel creer la pile web"
  type        = string
}

variable "subnet_ids" {
  description = "Subnets publics (deux zones de disponibilite minimum)"
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "Il faut au moins deux subnets (deux zones) pour l'ALB et l'ASG."
  }
}

variable "ami_id" {
  description = "AMI des instances (Amazon Linux 2023 : AWS CLI et agent SSM inclus)"
  type        = string
}

variable "instance_type" {
  description = "Type des instances"
  type        = string
  default     = "t3.micro"
}

variable "instance_profile_name" {
  description = "Profil d'instance IAM (LabInstanceProfile dans le Learner Lab)"
  type        = string
  default     = "LabInstanceProfile"
}

variable "min_size" {
  description = "Nombre minimum d'instances dans l'ASG"
  type        = number
  default     = 2

  validation {
    condition     = var.min_size >= 2
    error_message = "min_size doit valoir au moins 2 (haute disponibilite)."
  }
}

variable "max_size" {
  description = "Nombre maximum d'instances dans l'ASG"
  type        = number
  default     = 4
}
