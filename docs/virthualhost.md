xampp port 80
tomcat port 8080

edit /opt/lampp/etc/httpd.conf et confirmer Listen 80 et ServerName localhost:80.
Dans httpd.conf, il faut decommenter:
LoadModule rewrite_module modules/mod_rewrite.so
LoadModule proxy_module modules/mod_proxy.so
LoadModule proxy_http_module modules/mod_proxy_http.so
LoadModule alias_module modules/mod_alias.so
Include etc/extra/httpd-vhosts.conf

Creer /usr/local/cdn

On ajoute les permissions:
```sh


sudo chown -R $USER:$USER /usr/local/cdn
chmod -R o+rX /usr/local/cdn

chmod o+x /home/bryan /home/bryan/ITU /home/bryan/ITU/S5 \
  /home/bryan/ITU/S5/Framework \
  /home/bryan/ITU/S5/Framework/Projet_Sante \
  /home/bryan/ITU/S5/Framework/Projet_Sante/Main \
  /home/bryan/ITU/S5/Framework/Projet_Sante/Php

chmod -R o+rX /home/bryan/ITU/S5/Framework/Projet_Sante/Php
sudo chmod -R o+rX /usr/local/cdn/patient

```

Le virutalost dans /opt/lampp/etc/extra/httpd-vhosts.conf:

```sh

<VirtualHost *:80>
    ServerName patient.local
    ServerAlias localhost 127.0.0.1

    # Application PHP
    DocumentRoot "/home/itu/Lessons/S5/Web_Dynamique/SpringMVC_Framework/Projet/Php/public"
    <Directory "/home/itu/Lessons/S5/Web_Dynamique/SpringMVC_Framework/Projet/Php/public">
        AllowOverride All
        Require all granted
    </Directory>

    # CDN : images des QR codes
    Alias /cdn "/usr/local/cdn"
    <Directory "/usr/local/cdn">
        Options -Indexes
        Require all granted
    </Directory>

    # Relais vers l'app Java
    ProxyPass        /api http://localhost:8080/Projet_Sante2/api
    ProxyPassReverse /api http://localhost:8080/Projet_Sante2/api
</VirtualHost>


```