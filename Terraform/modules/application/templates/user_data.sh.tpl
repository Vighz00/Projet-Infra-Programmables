#!/bin/bash
# Execute une seule fois, au premier demarrage de l'instance (en root)
dnf install -y nginx
echo "<h1>${project} - ${env}</h1>" > /usr/share/nginx/html/index.html
systemctl enable --now nginx
