Utilisation de donnee: Ingenieur Data
1. Standard: exploitation et utiliation de donnees (app standard)
2. Machine Learning: classification et prediction. Apprentissage (Data Scientist). Ex: est ce que cette operation est frauduleuse ? Modele IF/ELSE. Algorithme sur des combinaisons de parametres. Comparaison des modeles.
3. Data Warehouse: DB relationnelle mais modelisation pour Dashboard (rapport, etat,...). Data Analyst
4. Big Data: distribution de stockage et traitement Map Reduce (ex: SELECT  sur bcq de donnee)

Pipeline:

## Etape 1:
1. Collect / Ingestion: source de donnees: csv, bd, capteurs, logs,...Enlever les doublons fournisseurs: mettre un identifiants identique pour chaque fournisseurs identique. Ex: personeA et personneA ont le meme id p

Exercies:
avoir des noms qui se ressemble un peu:  Rakoto, et Rakot.
mysql: genre, id, fms, libelle, adresse, categorie
postgres: nom, prenom, societe, date de naissance, lieu de naissance, CIN
excel: nif, stat, cin, libelle, tel

Utiliser un outils: source -> destination pour envoyer les donnes dans chaque base. Ou creer un programme (Java, Programme, SQL INSERT INTO SELECT si meme instanc

## Etape 2: Normalisation
Postgres; faire un nouveau schema
Savoir si c'est une societe ou une personne. Different traitement
Mysql: Si ccategorie NULL --> ce n est pas une societe
Potgres: Si societe existe c est une societe
Excel: si nif et stat existe, c est une societe

Type fournisseur: 1 = societe, 0 = personne

m = mysql, p = postgres, e = excel

3 programmes: 
prendre les donnees de 1 --> mettre dans une table. adapter les noms de colonnes

- eliminer minuscule et majuscule: Tout faire en majuscule
- enlever tout les espaces:RakotonarivoJean
- enlever tous les accents
- enlever underscore, tous les characters specifiatn
- uniformiser la date de naissance

nom et prenom en 1 seul colonne

Format de date differenet


# BUT:
3 table --> 1 table (avec + type fournisseur, et ressources)
### Comment ?
Creer un programme ou utiliser un outils: source --> traitement --> destination. 
Algorithme Levelstein: calculer la distance pour les mots
Algorithme Walkerq

# Next (en janvier): dedoubonage