decoupler: enregistrer patient ET sauvegarde qr code
Middleware: message broker
port 
Provider pour chaque language
2 Programmes:
- producer: celui qui produit le message. Dans une Queue. Choisir la Queue
- consumer: celui qui consomme le message. Choisir la Queue.
Message en chaine de charactere

id inserer dnas la queue. producer
consumer: programme standalone. Dnas une queur, Quand message vient, nouvelle id --> qrcode genere -> mettre dans le cdn

Le standalone qui genere le qr code devient consumer
Controller est le producer --> id --> mettre dans qeue
Niterface d administration: ave loging et mot de passe --> ou sont les qr codes creer, etc....

Creer un nouveau standalone, qui consume.