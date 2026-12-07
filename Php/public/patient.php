<?php
$config = require __DIR__ . '/../config.php';

$id = filter_input(INPUT_GET, 'id', FILTER_VALIDATE_INT);
if (!$id) {
    http_response_code(400);
    exit('Identifiant invalide');
}
$qrUrl = $config['cdn_url'] . "/patient/$id/qrcode/$id-qrcode.jpeg";
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Fiche patient</title>
</head>

<style>
    :root {
    --primary: #2c7be5;
    --primary-dark: #1a5bb8;
    --bg: #f4f6f9;
    --card-bg: #ffffff;
    --text: #2d3748;
    --text-muted: #718096;
    --border: #e2e8f0;
    --radius: 12px;
    --shadow: 0 4px 16px rgba(0, 0, 0, 0.06);
}

* {
    box-sizing: border-box;
}

body {
    margin: 0;
    padding: 2rem 1rem;
    min-height: 100vh;
    background: var(--bg);
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
    color: var(--text);
    line-height: 1.5;
    display: flex;
    flex-direction: column;
    align-items: center;
}

h1 {
    font-size: 1.75rem;
    font-weight: 700;
    color: var(--primary-dark);
    margin: 0 0 1.5rem;
    text-align: center;
    letter-spacing: -0.02em;
}

#message {
    color: var(--text-muted);
    font-size: 1rem;
    text-align: center;
    padding: 1rem;
}

#fiche {
    width: 100%;
    max-width: 520px;
    background: var(--card-bg);
    border-radius: var(--radius);
    box-shadow: var(--shadow);
    padding: 2rem;
    border: 1px solid var(--border);
}

#fiche p {
    display: flex;
    justify-content: space-between;
    align-items: baseline;
    gap: 1rem;
    margin: 0;
    padding: 0.75rem 0;
    border-bottom: 1px solid var(--border);
    font-size: 1rem;
}

#fiche p:last-of-type {
    border-bottom: none;
}

#fiche p strong {
    color: var(--text-muted);
    font-weight: 600;
    font-size: 0.875rem;
    text-transform: uppercase;
    letter-spacing: 0.03em;
    flex-shrink: 0;
}

#fiche p span {
    color: var(--text);
    font-weight: 500;
    text-align: right;
    word-break: break-word;
}

#fiche img {
    display: block;
    margin: 1.5rem auto 0;
    border-radius: 8px;
    border: 1px solid var(--border);
    padding: 8px;
    background: #fff;
}

/* Responsive */
@media (max-width: 480px) {
    body {
        padding: 1rem 0.75rem;
    }

    h1 {
        font-size: 1.4rem;
    }

    #fiche {
        padding: 1.25rem;
    }

    #fiche p {
        flex-direction: column;
        align-items: flex-start;
        gap: 0.25rem;
    }

    #fiche p span {
        text-align: left;
    }
}
</style>

<body>
    <h1>Fiche patient</h1>
    <p id="message">Chargement...</p>

    <div id="fiche" hidden>
        <p><strong>Nom :</strong> <span id="nom"></span></p>
        <p><strong>Prénom :</strong> <span id="prenom"></span></p>
        <p><strong>Date de naissance :</strong> <span id="date_naissance"></span></p>
        <p><strong>Sexe :</strong> <span id="sexe"></span></p>
        <p><strong>Téléphone :</strong> <span id="telephone"></span></p>
        <p><strong>Adresse :</strong> <span id="adresse"></span></p>
        <p><strong>Email :</strong> <span id="email"></span></p>
        <img src="<?= htmlspecialchars($qrUrl) ?>" alt="QR code du patient" width="200">
    </div>

    <script>
        const id = <?= $id ?>;

        fetch('/api/patient?id=' + id)
            .then(r => {
                if (!r.ok) throw new Error('Erreur ' + r.status);
                return r.json();
            })
            .then(p => {
                if (!p) {
                    document.getElementById('message').textContent = 'Patient introuvable.';
                    return;
                }
                document.getElementById('nom').textContent = p.nom;
                document.getElementById('prenom').textContent = p.prenom;
                document.getElementById('date_naissance').textContent = p.dateNaissance;
                document.getElementById('sexe').textContent = p.sexeLibelle;
                document.getElementById('telephone').textContent = p.telephone ?? '';
                document.getElementById('adresse').textContent = p.adresse ?? '';
                document.getElementById('email').textContent = p.email;
                document.getElementById('message').hidden = true;
                document.getElementById('fiche').hidden = false;
            })
            .catch(() => {
                document.getElementById('message').textContent = 'Impossible de charger le patient.';
            });
    </script>
</body>
</html>