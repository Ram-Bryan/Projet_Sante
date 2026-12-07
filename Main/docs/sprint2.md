## Infos:
definir le repertoir des cdn pour le qrcode
apache pour les qrcode. VirtualHost 

url = src.../1/1-qrcode.jpeg

miconnnecte --> creer qrcode par rapport a l'url donner --> manana jpeg et mettre dans le cdn

## Taches
PatientController:
creer methode:
getAll() --> return json

Autonome (tsy web):
recupere tous les patients, HTTP call getAll()
Boucle patient --> generer qrcode --> save les qrcode dans un cdn local: /usr/local/cdn/patient/{id}/qrcode/{id}-qrcode.jpg

patient/{id}/qrcode/{id}-qrcode.jpeg. If not exist yet, creer
Info dans le qrcode: le lien http:/localhost:{port}/patient/{id} 

le lien du qrcode et le lien du cdn sont des variables qu'on definit dans web.xml ou application.properties.

## Plus tard:
Utiliser VirtualHost
VirtualHost --> 1 lien = 1 ressources/1 repertoire

Php --> call Ajax to Java
VirulHost --> va dans php --> call findById Ajax (et non le qrcode) et utilise Rewrite URL
On utilise le qrcode dans la fiche du patient
Afficher ilay sary QRCode dans la fiche du patient
0
Framework ny php
