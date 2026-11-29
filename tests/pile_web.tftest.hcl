# Tests du module pile web, sans AWS (provider simule)
mock_provider "aws" {}

variables {
  environment = "dev"
  vpc_id      = "vpc-12345678"
  subnet_ids  = ["subnet-aaaa1111", "subnet-bbbb2222"]
  ami_id      = "ami-12345678"
}

run "imdsv2_obligatoire" {
  command = plan
  assert {
    condition     = aws_launch_template.web.metadata_options[0].http_tokens == "required"
    error_message = "IMDSv2 doit etre exige sur le Launch Template"
  }
}

run "asg_minimum_deux_instances" {
  command = plan
  assert {
    condition     = aws_autoscaling_group.web.min_size >= 2
    error_message = "L'ASG doit garder au moins deux instances"
  }
  assert {
    condition     = aws_autoscaling_group.web.health_check_type == "ELB"
    error_message = "Le health check de l'ASG doit etre de type ELB"
  }
}

run "sg_web_sans_cidr_ni_ssh" {
  command = plan
  assert {
    condition     = alltrue([for r in aws_security_group.web.ingress : length(coalesce(r.cidr_blocks, [])) == 0])
    error_message = "Le SG web ne doit accepter aucun CIDR : seulement le SG de l'ALB"
  }
  assert {
    condition     = alltrue([for r in aws_security_group.web.ingress : r.from_port != 22])
    error_message = "Aucun port SSH ne doit etre ouvert sur les instances"
  }
}

run "refuse_environnement_inconnu" {
  command   = plan
  variables {
    environment = "staging"
  }
  expect_failures = [var.environment]
}

run "refuse_une_seule_instance" {
  command   = plan
  variables {
    min_size = 1
  }
  expect_failures = [var.min_size]
}

run "refuse_un_seul_subnet" {
  command   = plan
  variables {
    subnet_ids = ["subnet-aaaa1111"]
  }
  expect_failures = [var.subnet_ids]
}
