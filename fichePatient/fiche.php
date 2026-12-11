<?php
require_once __DIR__ . '/api_client.php';

// L'id vient de l'URL scannée : on le valide avant tout
$id = filter_input(INPUT_GET, 'id', FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
$patient = $id ? chargerPatient($id) : null;
$ordonnances = $patient ? chargerOrdonnances($id) : null;

if (!$patient) {
    http_response_code($id ? 404 : 400);
}

// Même hôte que la page, mais sur le port du CDN
const CDN_PORT = 8082;
$hote = parse_url('http://' . ($_SERVER['HTTP_HOST'] ?? 'localhost'), PHP_URL_HOST);
if (!$hote || !preg_match('/^[A-Za-z0-9.\-\[\]:]+$/', $hote)) {
    $hote = 'localhost';
}
$urlQr = "http://$hote:" . CDN_PORT . "/patient/$id/qrcode/$id-qrcode.jpeg";
?>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Fiche patient</title>
  <style>
    :root {
      --bg: #f3f6f7; --surface: #fff; --ink: #15292f; --muted: #5b6e75; --line: #dce5e8;
      --primary: #0f766e; --primary-dark: #0a5851; --primary-soft: #e3f2f0;
      --danger: #b42318; --danger-soft: #fdeceb; --radius: 10px;
      --font: "Segoe UI", system-ui, -apple-system, "Helvetica Neue", Arial, sans-serif;
    }
    *, *::before, *::after { box-sizing: border-box; }
    body { margin: 0; min-height: 100vh; padding: 40px 20px; background: var(--bg); color: var(--ink); font: 15px/1.5 var(--font); }
    a { color: var(--primary); text-decoration: none; }
    a:hover { text-decoration: underline; }
    :focus-visible { outline: 3px solid #5eb8ae; outline-offset: 3px; }
    h1, h2, p { margin-top: 0; }
    h1, h2 { line-height: 1.25; }
    .page { width: min(920px, 100%); margin: 0 auto; }
    .page-heading { margin-bottom: 24px; }
    .eyebrow { margin: 0 0 6px; color: var(--primary); font-size: 13px; font-weight: 700; letter-spacing: .08em; text-transform: uppercase; }
    .page-heading h1 { margin: 0; font-size: clamp(26px, 4vw, 34px); }
    .page-heading p:last-child { margin: 8px 0 0; color: var(--muted); }
    .patient-card, .section-card { overflow: hidden; border: 1px solid var(--line); border-radius: var(--radius); background: var(--surface); }
    .patient-card { display: grid; grid-template-columns: minmax(0, 1fr) 260px; margin-bottom: 24px; }
    .patient-info { padding: 24px; }
    .patient-info h2 { margin: 0 0 20px; font-size: 18px; }
    .details { display: grid; grid-template-columns: 180px minmax(0, 1fr); margin: 0; }
    .details dt, .details dd { margin: 0; padding: 12px 16px; border-bottom: 1px solid var(--line); }
    .details dt { color: var(--muted); font-weight: 600; background: #f7fafa; }
    .details dt:last-of-type, .details dd:last-of-type { border-bottom: 0; }
    .qr-panel { display: flex; flex-direction: column; align-items: center; justify-content: center; padding: 24px; border-left: 1px solid var(--line); background: #f7fafa; text-align: center; }
    .qr-panel h2 { margin: 0 0 14px; font-size: 16px; }
    .qrcode { display: block; width: min(200px, 100%); height: auto; padding: 8px; border: 1px solid var(--line); border-radius: 8px; background: #fff; }
    .section-card { margin-bottom: 24px; }
    .section-head { display: flex; align-items: center; justify-content: space-between; gap: 12px; padding: 18px 24px; border-bottom: 1px solid var(--line); }
    .section-head h2 { margin: 0; font-size: 18px; }
    .count { padding: 3px 10px; border-radius: 999px; background: var(--primary-soft); color: var(--primary-dark); font-size: 13px; font-weight: 600; white-space: nowrap; }
    .prescription-list { display: grid; gap: 12px; padding: 16px; }
    .ordonnance { display: block; padding: 18px 20px; border: 1px solid var(--line); border-radius: 8px; color: var(--ink); transition: border-color .15s, background .15s; }
    .ordonnance:hover { border-color: var(--primary); background: var(--primary-soft); text-decoration: none; }
    .ordonnance-link:focus-visible { outline-offset: 2px; }
    .prescription-date { display: block; color: var(--primary-dark); font-size: 16px; font-weight: 700; }
    .prescription-meta { margin: 5px 0 12px; color: var(--muted); }
    .prescription-action { color: var(--primary); font-weight: 600; }
    .empty, .error { margin: 0; padding: 20px 24px; }
    .empty { color: var(--muted); }
    .error { border: 1px solid #f1c4c0; border-radius: 8px; background: var(--danger-soft); color: var(--danger); }
    .error-card { padding: 20px 24px; }
    .error-card .error { padding: 0; border: 0; background: transparent; }
    @media (max-width: 640px) {
      body { padding: 24px 14px; }
      .patient-card { grid-template-columns: 1fr; }
      .qr-panel { border-top: 1px solid var(--line); border-left: 0; }
      .details { grid-template-columns: 1fr; }
      .details dt { padding-bottom: 3px; border-bottom: 0; }
      .details dd { padding-top: 2px; }
      .details dt:last-of-type { border-bottom: 0; }
      .patient-info { padding: 20px; }
      .section-head { padding: 16px 18px; }
    }
    @media (prefers-reduced-motion: reduce) { *, *::before, *::after { transition: none !important; } }
  </style>
</head>
<body>
<main class="page">
  <?php if (!$patient): ?>
    <header class="page-heading">
      <p class="eyebrow">InfoPatient</p>
      <h1>Fiche patient</h1>
    </header>
    <section class="section-card error-card" role="alert">
      <p class="error"><?= $id ? 'Patient introuvable.' : 'Identifiant invalide.' ?></p>
    </section>
  <?php else: ?>
    <header class="page-heading">
      <p class="eyebrow">InfoPatient · Dossier médical</p>
      <h1>Fiche patient</h1>
      <p>Informations et historique des ordonnances.</p>
    </header>

    <section class="patient-card" aria-label="Informations du patient">
      <div class="patient-info">
        <h2>Informations personnelles</h2>
        <dl class="details">
          <dt>Nom</dt><dd><?= h($patient['nom'] ?? '') ?></dd>
          <dt>Prénom</dt><dd><?= h($patient['prenom'] ?? '') ?></dd>
          <dt>Sexe</dt><dd><?= h($patient['sexe'] ?? '') ?></dd>
          <dt>Date de naissance</dt><dd><?= h($patient['dateNaissance'] ?? '') ?></dd>
        </dl>
      </div>
      <div class="qr-panel">
        <h2>Code QR du patient</h2>
        <img class="qrcode"
           src="<?= h($urlQr) ?>"
           alt="Code QR de <?= h($patient['prenom'] ?? '') ?> <?= h($patient['nom'] ?? '') ?>">
      </div>
    </section>

    <section class="section-card">
      <div class="section-head">
        <h2>Ordonnances</h2>
        <?php if (is_array($ordonnances)): ?>
          <span class="count"><?= count($ordonnances) ?> ordonnance(s)</span>
        <?php endif; ?>
      </div>
      <?php if ($ordonnances === null): ?>
        <p class="error" role="alert">Impossible de charger les ordonnances pour le moment.</p>
      <?php elseif (!$ordonnances): ?>
        <p class="empty">Aucune ordonnance.</p>
      <?php else: ?>
        <div class="prescription-list">
          <?php foreach ($ordonnances as $o): ?>
            <a class="ordonnance ordonnance-link" href="ordonnance.php?patientId=<?= (int) $id ?>&amp;id=<?= (int) ($o['id'] ?? 0) ?>">
              <strong class="prescription-date"><?= h($o['dateHeure'] ?? '') ?></strong>
              <p class="prescription-meta">
                <?= h($o['emplacement'] ?? '') ?> · Dr <?= h($o['nomDocteur'] ?? '') ?>
              </p>
              <span class="prescription-action">Consulter le d&eacute;tail &rarr;</span>
            </a>
          <?php endforeach; ?>
        </div>
      <?php endif; ?>
    </section>
  <?php endif; ?>
</main>
</body>
</html>