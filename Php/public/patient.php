<?php
$config = require __DIR__ . '/../config.php';

function apiGetJson(string $url): ?array
{
    $context = stream_context_create([
        'http' => [
            'method' => 'GET',
            'timeout' => 5,
            'ignore_errors' => true,
        ],
    ]);
    $response = @file_get_contents($url, false, $context);
    if ($response === false) {
        return null;
    }
    $data = json_decode($response, true);
    return is_array($data) ? $data : null;
}

function escapeHtml($value): string
{
    return htmlspecialchars((string) ($value ?? ''), ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}

$id = filter_input(INPUT_GET, 'id', FILTER_VALIDATE_INT);
if (!$id) {
    http_response_code(400);
    exit('Identifiant invalide');
}
$qrUrl = $config['cdn_url'] . "/patient/$id/qrcode/$id-qrcode.jpeg";
$apiBaseUrl = rtrim($config['api_url'], '/');
$patient = apiGetJson($apiBaseUrl . '/patient?id=' . rawurlencode((string) $id));
$consultations = apiGetJson($apiBaseUrl . '/patient/consultations?id=' . rawurlencode((string) $id)) ?? [];
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Fiche patient</title>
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
<link rel="stylesheet" href="style.css">
</head>

<body class="php-patient">
    <h1 class="page-title">Fiche patient</h1>
    <?php if ($patient === null): ?>
        <p id="message">Patient introuvable ou API Java indisponible.</p>
    <?php else: ?>
    <div class="php-fiche">
        <p><strong>Nom :</strong> <span><?= escapeHtml($patient['nom'] ?? '') ?></span></p>
        <p><strong>Prenom :</strong> <span><?= escapeHtml($patient['prenom'] ?? '') ?></span></p>
        <p><strong>Date de naissance :</strong> <span><?= escapeHtml($patient['dateNaissance'] ?? '') ?></span></p>
        <p><strong>Sexe :</strong> <span><?= escapeHtml($patient['sexeLibelle'] ?? '') ?></span></p>
        <p><strong>Telephone :</strong> <span><?= escapeHtml($patient['telephone'] ?? '') ?></span></p>
        <p><strong>Adresse :</strong> <span><?= escapeHtml($patient['adresse'] ?? '') ?></span></p>
        <p><strong>Email :</strong> <span><?= escapeHtml($patient['email'] ?? '') ?></span></p>
        <img src="<?= escapeHtml($qrUrl) ?>" alt="QR code du patient" width="200">
        <section class="history-section" aria-labelledby="history-title">
            <h2 id="history-title">Historique des consultations</h2>
            <?php if ($consultations === []): ?>
                <p class="muted">Aucune consultation enregistree.</p>
            <?php else: foreach ($consultations as $consultation): ?>
                <details class="consultation-entry">
                    <summary>
                        <span><strong><?= escapeHtml($consultation['dateConsultation'] ?? '') ?></strong><small><?= escapeHtml($consultation['batiment'] ?? '') ?> · Dr <?= escapeHtml($consultation['medecinNom'] ?? '') ?></small></span>
                        <span class="consultation-vitals"><?= escapeHtml($consultation['tension'] ?? '') ?> mmHg · <?= escapeHtml($consultation['bpm'] ?? '') ?> bpm</span>
                    </summary>
                    <div class="consultation-content">
                        <div class="vitals-grid">
                            <div><small>Poids</small><strong><?= escapeHtml($consultation['poids'] ?? '') ?> kg</strong></div>
                            <div><small>Temperature</small><strong><?= escapeHtml($consultation['temperature'] ?? '') ?> °C</strong></div>
                            <div><small>Frequence cardiaque</small><strong><?= escapeHtml($consultation['bpm'] ?? '') ?> bpm</strong></div>
                            <div><small>Tension</small><strong><?= escapeHtml($consultation['tension'] ?? '') ?> mmHg</strong></div>
                        </div>
                        <?php $ordonnance = $consultation['ordonnance'] ?? null; ?>
                        <?php if (!is_array($ordonnance)): ?>
                            <p class="muted">Aucune ordonnance pour cette consultation.</p>
                        <?php else: ?>
                            <div class="prescription-block">
                                <h3>Ordonnance du <?= escapeHtml($ordonnance['dateOrdonnance'] ?? '') ?></h3>
                                <ul class="prescription-list">
                                    <?php foreach (($ordonnance['medicaments'] ?? []) as $medicament): ?>
                                        <li><strong><?= escapeHtml($medicament['medicament'] ?? '') ?></strong><span>Matin <?= escapeHtml($medicament['doseMatin'] ?? '0') ?> · Midi <?= escapeHtml($medicament['doseMidi'] ?? '0') ?> · Soir <?= escapeHtml($medicament['doseSoir'] ?? '0') ?></span><small><?= escapeHtml($medicament['dureeJours'] ?? '') ?> jour(s)<?= empty($medicament['instructions']) ? '' : ' · ' . escapeHtml($medicament['instructions']) ?></small></li>
                                    <?php endforeach; ?>
                                </ul>
                            </div>
                        <?php endif; ?>
                    </div>
                </details>
            <?php endforeach; endif; ?>
        </section>
    </div>
    <?php endif; ?>

    </body>
</html>
