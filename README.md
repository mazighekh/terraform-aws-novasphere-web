terraform-aws-novasphere-web
Module Terraform de la « pile web » NovaSphere : un Application Load Balancer devant un groupe d'auto-scaling d'instances, avec des Security Groups chaînés et un script de démarrage qui lit le secret applicatif dans Parameter Store.

Le réseau (VPC, subnets) n'est pas créé ici : il est fourni par l'appelant.

Ce que crée le module
Ressource	Rôle
aws_security_group.alb	Port 80 ouvert à Internet, vers l'ALB uniquement
aws_security_group.web	Port 80 accepté uniquement depuis le SG de l'ALB ; aucun port 22
aws_launch_template.web	Image, type, profil d'instance, IMDSv2 obligatoire, script de démarrage
aws_lb.web	ALB public sur les subnets fournis, en-têtes invalides rejetés
aws_lb_target_group.web	Health check HTTP sur / (code 200)
aws_lb_listener.http	Écoute sur le port 80, transfert vers le target group
aws_autoscaling_group.web	Au moins 2 instances, health check ELB, remplacement progressif (instance_refresh)
Utilisation
module "web" {
  source = "git::https://github.com/mazighekh/terraform-aws-novasphere-web.git?ref=v1.1.1"

  environment           = "dev"
  vpc_id                = module.vpc.vpc_id
  subnet_ids            = module.vpc.public_subnets
  ami_id                = data.aws_ami.al2023.id
  instance_type         = "t3.micro"
  instance_profile_name = "LabInstanceProfile"
}
Le module ne contient aucun bloc provider : il utilise celui de l'environnement qui l'appelle. L'image doit contenir l'AWS CLI (Amazon Linux 2023 recommandé).

Entrées
Nom	Type	Défaut	Description
environment	string	—	dev ou prod (validé)
vpc_id	string	—	VPC de la pile
subnet_ids	list(string)	—	Subnets publics, au moins 2 (validé)
ami_id	string	—	Image des instances
instance_type	string	t3.micro	Type des instances
instance_profile_name	string	LabInstanceProfile	Profil d'instance IAM
min_size	number	2	Minimum d'instances, au moins 2 (validé)
max_size	number	4	Maximum d'instances
project	string	novasphere	Préfixe des noms et du chemin du secret
Sorties
Nom	Description
alb_dns_name	Nom DNS de l'ALB (URL de l'application)
target_group_arn	ARN du target group
asg_name	Nom du groupe d'auto-scaling
Secret applicatif
Au démarrage, chaque instance lit /<project>/<environment>/db_password (Parameter Store, SecureString) avec les droits de son profil d'instance, l'écrit dans /etc/<project>/app.conf (droits 0640) et affiche sur sa page « Secret charge : oui » suivi d'une empreinte tronquée. La valeur n'est jamais affichée ni placée dans user_data. Le paramètre est créé par l'appelant.

Tests
terraform init -backend=false
terraform test
Six tests (tests/pile_web.tftest.hcl) avec un mock_provider "aws" : aucune ressource créée, coût nul. Ils vérifient IMDSv2, l'ASG (au moins 2 instances, health check ELB), l'absence de CIDR et de port 22 sur le SG des instances, et le refus des valeurs invalides (environment, min_size, subnet_ids). La CI (.github/workflows/tests.yml) lance fmt -check, validate et terraform test à chaque PR et push.

Versions
Tag	Contenu
v1.0.0	Pile web : SG chaînés, Launch Template IMDSv2, ALB, ASG
v1.1.0	Ajout des tests terraform test — formatage incorrect, CI rouge : ne pas utiliser
v1.1.1	Correction du formatage des tests — version recommandée
Une version publiée n'est jamais modifiée : une correction ou une évolution donne un nouveau tag.
