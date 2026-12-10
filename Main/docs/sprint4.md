Consultation:
On se connecte en tant que medecin
On choisi un patient et un batiment 
On prend les parametre du patients: tension, poids, temperature, bpm
--> Ensuite on cree une ordonnace:

Ordonnance:
Libre de choisir les medicaments
posologie matin midi soir
combien / jours

But: 
Quand on va dans fiche (php ou java): on voir l infos du client + l histoirqu des cnosutaliton et ordonnances
Dnoc le qrcode montre la fiche aussi avec les histoirque

DB ?
add role medecin
table batiment: id, nom
table consultation: id, id patient, id_batiment, date, tension, poinds, temperature, bpm
table medicaments: id, libelle, description
table ordonnance: id, id consultation, date
table ordonnace_fille: id, id ordonnace, id medicament, posologie, freq_jour


Mais on m a conseiller de faire une table d association: id paitnet, consultation et ordonnace
Commment fare la posologie ? genr ematin midi et soir dans la base ?