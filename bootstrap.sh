#!/bin/bash
# Amorcage : nginx + lecture du secret de l'environnement via le profil d'instance (IMDSv2).
dnf install -y nginx
SECRET=$(aws ssm get-parameter --region ${region} --name "/${project}/${environment}/db_password" --with-decryption --query Parameter.Value --output text 2>/dev/null)
install -d -m 0750 /etc/${project}
if [ -n "$SECRET" ]; then umask 027; printf 'DB_PASSWORD=%s\n' "$SECRET" > /etc/${project}/app.conf; CHARGE="oui ($(printf '%s' "$SECRET" | sha256sum | cut -c1-8))"; else CHARGE="non"; fi
unset SECRET
echo "<h1>NovaSphere v2 - ${environment}</h1><p>Hote : $(hostname)</p><p>Secret charge : $CHARGE</p>" > /usr/share/nginx/html/index.html
systemctl enable --now nginx
