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
header('Content-Type: text/html; charset=UTF-8');
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Fiche patient</title>
    <style>
        /* @import url('https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Manrope:wght@500;600;700;800&display=swap'); */

:root {
    color-scheme: light;
    --ink: #172a2c;
    --muted: #647476;
    --line: #dce5e2;
    --paper: #fff;
    --canvas: #f3f7f5;
    --teal: #087e78;
    --teal-dark: #05635f;
    --mint: #d9efea;
    --coral: #b94a3c;
    --font-body: 'DM Sans', sans-serif;
    --font-display: 'Manrope', sans-serif;
}

* { box-sizing: border-box; }
body.php-patient {
    display: block;
    min-height: 100vh;
    padding: 0;
    background: var(--canvas);
    color: var(--ink);
    font-family: var(--font-body);
    line-height: 1.5;
}

.portal-header {
    display: flex;
    min-height: 68px;
    align-items: center;
    justify-content: space-between;
    padding: 0 max(5.5%, calc((100% - 1120px) / 2));
    border-bottom: 1px solid var(--line);
    background: var(--paper);
}
.portal-brand {
    display: inline-flex;
    align-items: center;
    gap: 10px;
    color: var(--ink);
    font-family: var(--font-display);
    font-size: 18px;
    font-weight: 800;
    text-decoration: none;
}
.portal-mark {
    display: grid;
    width: 30px;
    height: 30px;
    place-items: center;
    border-radius: 7px;
    background: var(--teal);
    color: #fff;
    font-size: 22px;
}
.portal-label { color: var(--muted); font-size: 12px; font-weight: 700; }
.patient-page { width: min(1120px, 89%); margin: 44px auto 80px; }
.page-title {
    margin: 0 0 24px;
    color: var(--ink);
    font-family: var(--font-display);
    font-size: 30px;
    font-weight: 800;
    line-height: 1.2;
    text-align: left;
}
.php-fiche {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 0 28px;
    padding: 24px 28px;
    border: 1px solid var(--line);
    border-radius: 7px;
    background: var(--paper);
}
.php-fiche > p {
    display: grid;
    grid-template-columns: minmax(110px, .7fr) minmax(0, 1.3fr);
    align-items: baseline;
    gap: 12px;
    margin: 0;
    padding: 14px 0;
    border-bottom: 1px solid #e9efed;
}
.php-fiche > p strong {
    color: var(--muted);
    font-size: 11px;
    font-weight: 700;
    letter-spacing: .4px;
    text-transform: uppercase;
}
.php-fiche > p span { overflow-wrap: anywhere; font-weight: 600; }
.php-fiche > img {
    grid-column: 1 / -1;
    width: 176px;
    height: auto;
    margin: 24px auto 0;
    padding: 8px;
    border: 1px solid var(--line);
    border-radius: 6px;
    background: #fff;
}
.history-section { grid-column: 1 / -1; margin-top: 30px; }
.history-section > h2 {
    margin: 0 0 14px;
    font-family: var(--font-display);
    font-size: 22px;
}
.muted { color: var(--muted); }
.consultation-entry { margin-top: 9px; border: 1px solid var(--line); border-radius: 6px; background: #fff; }
.consultation-entry summary {
    display: flex;
    min-height: 66px;
    align-items: center;
    justify-content: space-between;
    gap: 18px;
    padding: 12px 15px;
    cursor: pointer;
    list-style: none;
}
.consultation-entry summary::-webkit-details-marker { display: none; }
.consultation-entry summary > span:first-child { display: grid; gap: 3px; }
.consultation-entry summary small { margin: 0; color: var(--muted); }
.consultation-vitals { flex: 0 0 auto; color: var(--teal-dark); font-size: 13px; font-weight: 700; }
.consultation-content { padding: 4px 16px 16px; border-top: 1px solid var(--line); }
.vitals-grid { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 14px; margin: 15px 0; }
.vitals-grid > div { display: grid; gap: 3px; }
.vitals-grid small, .prescription-list small, .prescription-list span { color: var(--muted); font-size: 12px; }
.prescription-block { padding-top: 14px; border-top: 1px solid var(--line); }
.prescription-block h3 { margin: 0 0 10px; font-family: var(--font-display); font-size: 17px; }
.prescription-list { display: grid; gap: 8px; margin: 0; padding: 0; list-style: none; }
.prescription-list li {
    display: grid;
    grid-template-columns: minmax(120px, .7fr) minmax(220px, 1.5fr) minmax(100px, .8fr);
    gap: 12px;
    align-items: baseline;
    padding: 10px 0;
    border-top: 1px solid #e9efed;
}
body.php-patient #message {
    width: min(1120px, 89%);
    margin: 40px auto;
    padding: 16px 18px;
    border: 1px solid #f0c9c3;
    border-radius: 5px;
    background: #fff1ee;
    color: #973b31;
    text-align: left;
}

@media (max-width: 760px) {
    .patient-page { margin-top: 32px; }
    .php-fiche { padding: 20px; }
    .vitals-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
    .prescription-list li { grid-template-columns: 1fr; gap: 4px; }
}
@media (max-width: 520px) {
    .portal-header { min-height: 60px; padding: 0 5%; }
    .portal-label { font-size: 10px; }
    .patient-page { width: 92%; }
    .page-title { font-size: 26px; }
    .php-fiche { grid-template-columns: 1fr; padding: 17px; }
    .php-fiche > p { grid-template-columns: 1fr; gap: 4px; }
    .php-fiche > img, .history-section { grid-column: auto; }
    .consultation-entry summary { align-items: flex-start; flex-direction: column; }
}
    </style>
    <link rel="stylesheet" href="patient.css">
</head>

<body class="php-patient">
    <header class="portal-header">
        <a class="portal-brand" href="#"><span class="portal-mark">+</span>Sante</a>
        <span class="portal-label">ESPACE PATIENT</span>
    </header>
    <main class="patient-page">
    <h1 class="page-title">Fiche patient</h1>
    <?php if ($patient === null): ?>
        <p id="message">Patient introuvable ou API Java indisponible.</p>
    <?php else: ?>
    <div class="php-fiche">
        <p><strong>Nom :</strong> <span><?= escapeHtml($patient['nom'] ?? '') ?></span></p>
        <p><strong>Prénom :</strong> <span><?= escapeHtml($patient['prenom'] ?? '') ?></span></p>
        <p><strong>Date de naissance :</strong> <span><?= escapeHtml($patient['dateNaissance'] ?? '') ?></span></p>
        <p><strong>Sexe :</strong> <span><?= escapeHtml($patient['sexeLibelle'] ?? '') ?></span></p>
        <p><strong>Téléphone :</strong> <span><?= escapeHtml($patient['telephone'] ?? '') ?></span></p>
        <p><strong>Adresse :</strong> <span><?= escapeHtml($patient['adresse'] ?? '') ?></span></p>
        <p><strong>E-mail :</strong> <span><?= escapeHtml($patient['email'] ?? '') ?></span></p>
        <img src="<?= escapeHtml($qrUrl) ?>" alt="QR code du patient" width="200">
        <section class="history-section" aria-labelledby="history-title">
            <h2 id="history-title">Historique des consultations</h2>
            <?php if ($consultations === []): ?>
                <p class="muted">Aucune consultation enregistrée.</p>
            <?php else: foreach ($consultations as $consultation): ?>
                <details class="consultation-entry">
                    <summary>
                        <span><strong><?= escapeHtml($consultation['dateConsultation'] ?? '') ?></strong><small><?= escapeHtml($consultation['batiment'] ?? '') ?> · Dr <?= escapeHtml($consultation['medecinNom'] ?? '') ?></small></span>
                        <span class="consultation-vitals"><?= escapeHtml($consultation['tension'] ?? '') ?> mmHg · <?= escapeHtml($consultation['bpm'] ?? '') ?> bpm</span>
                    </summary>
                    <div class="consultation-content">
                        <div class="vitals-grid">
                            <div><small>Poids</small><strong><?= escapeHtml($consultation['poids'] ?? '') ?> kg</strong></div>
                            <div><small>Température</small><strong><?= escapeHtml($consultation['temperature'] ?? '') ?> °C</strong></div>
                            <div><small>Fréquence cardiaque</small><strong><?= escapeHtml($consultation['bpm'] ?? '') ?> bpm</strong></div>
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
    </main>
</body>
</html>
