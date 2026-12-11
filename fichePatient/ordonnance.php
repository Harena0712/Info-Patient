<?php
require_once __DIR__ . '/api_client.php';

$patientId = filter_input(INPUT_GET, 'patientId', FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
$ordonnanceId = filter_input(INPUT_GET, 'id', FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
$ordonnance = ($patientId && $ordonnanceId) ? chargerOrdonnance($ordonnanceId) : null;

if ($patientId && $ordonnance && (int) ($ordonnance['idPatient'] ?? 0) !== $patientId) {
    $ordonnance = null;
}

if (!$patientId || !$ordonnanceId) {
    http_response_code(400);
} elseif (!$ordonnance) {
    http_response_code(404);
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>D&eacute;tail de l'ordonnance</title>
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
    .back-link { display: inline-block; margin-bottom: 20px; color: var(--primary-dark); font-weight: 600; }
    .page-heading { margin-bottom: 24px; }
    .eyebrow { margin: 0 0 6px; color: var(--primary); font-size: 13px; font-weight: 700; letter-spacing: .08em; text-transform: uppercase; }
    .page-heading h1 { margin: 0; font-size: clamp(26px, 4vw, 34px); }
    .page-heading p:last-child { margin: 8px 0 0; color: var(--muted); }
    .card { overflow: hidden; margin: 0 0 20px; border: 1px solid var(--line); border-radius: var(--radius); background: var(--surface); }
    .card-head { padding: 18px 24px; border-bottom: 1px solid var(--line); }
    .card-head h2 { margin: 0; font-size: 18px; }
    .card-body { padding: 24px; }
    .details { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 12px; margin: 0; }
    .detail-item { min-width: 0; padding: 14px 16px; border: 1px solid var(--line); border-radius: 8px; background: #f7fafa; }
    .details dt { margin: 0 0 4px; color: var(--muted); font-size: 13px; font-weight: 600; }
    .details dd { margin: 0; overflow-wrap: anywhere; font-weight: 600; }
    .medicine-list { overflow-x: auto; }
    table { width: 100%; border-collapse: collapse; }
    th, td { padding: 14px 16px; border-bottom: 1px solid var(--line); text-align: left; vertical-align: middle; }
    th { background: #f7fafa; color: var(--muted); font-size: 13px; font-weight: 600; }
    tbody tr:last-child td { border-bottom: 0; }
    .empty { margin: 0; padding: 18px 0; color: var(--muted); }
    .error-card { padding: 20px 24px; border-color: #f1c4c0; background: var(--danger-soft); color: var(--danger); }
    .error-card h2 { margin: 0 0 6px; font-size: 18px; }
    .error-card p { margin: 0; }
    .actions { display: flex; flex-wrap: wrap; gap: 12px; margin-top: 24px; }
    .btn { display: inline-block; padding: 10px 18px; border: 1px solid var(--primary); border-radius: 8px; background: var(--primary); color: #fff; font: inherit; font-weight: 600; }
    .btn:hover { border-color: var(--primary-dark); background: var(--primary-dark); color: #fff; text-decoration: none; }
    .btn-secondary { background: var(--surface); color: var(--primary-dark); }
    .btn-secondary:hover { border-color: var(--primary); background: var(--primary-soft); color: var(--primary-dark); }
    @media (max-width: 640px) {
      body { padding: 24px 14px; }
      .card-head, .card-body { padding: 18px; }
      .details { grid-template-columns: 1fr; }
      .medicine-list { margin-right: -18px; }
      th, td { padding: 12px; }
    }
  </style>
</head>
<body>
<main class="page">
  <a class="back-link" href="fiche.php?id=<?= (int) ($patientId ?: 0) ?>">&larr; Retour &agrave; la fiche patient</a>
  <?php if (!$ordonnance): ?>
    <header class="page-heading">
      <p class="eyebrow">InfoPatient · Dossier médical</p>
      <h1>Ordonnance introuvable</h1>
    </header>
    <section class="card error-card" role="alert">
      <h2>Impossible de charger cette ordonnance.</h2>
      <p>V&eacute;rifiez le lien ou retournez &agrave; la fiche patient.</p>
    </section>
  <?php else: ?>
    <header class="page-heading">
      <p class="eyebrow">InfoPatient · Dossier médical</p>
      <h1>D&eacute;tail de l'ordonnance</h1>
      <p><?= h($ordonnance['prenomPatient'] ?? '') ?> <?= h($ordonnance['nomPatient'] ?? '') ?> · <?= h($ordonnance['dateHeure'] ?? '') ?></p>
    </header>

    <section class="card">
      <div class="card-head"><h2>Informations de la consultation</h2></div>
      <div class="card-body">
        <dl class="details">
          <div class="detail-item"><dt>Patient</dt><dd><?= h($ordonnance['prenomPatient'] ?? '') ?> <?= h($ordonnance['nomPatient'] ?? '') ?></dd></div>
          <div class="detail-item"><dt>Date et heure</dt><dd><?= h($ordonnance['dateHeure'] ?? '') ?></dd></div>
          <div class="detail-item"><dt>Emplacement</dt><dd><?= h($ordonnance['emplacement'] ?? '') ?></dd></div>
          <div class="detail-item"><dt>M&eacute;decin</dt><dd><?= h($ordonnance['nomDocteur'] ?? '') ?></dd></div>
        </dl>
      </div>
    </section>

    <section class="card">
      <div class="card-head"><h2>Constantes</h2></div>
      <div class="card-body">
        <dl class="details">
          <div class="detail-item"><dt>Temp&eacute;rature</dt><dd><?= h($ordonnance['temperature'] ?? '') ?> &deg;C</dd></div>
          <div class="detail-item"><dt>Poids</dt><dd><?= h($ordonnance['poids'] ?? '') ?> kg</dd></div>
          <div class="detail-item"><dt>Pulsation</dt><dd><?= h($ordonnance['pulsation'] ?? '') ?></dd></div>
          <div class="detail-item"><dt>Tension systolique</dt><dd><?= h($ordonnance['tensionSystolique'] ?? '') ?></dd></div>
          <div class="detail-item"><dt>Tension diastolique</dt><dd><?= h($ordonnance['tensionDiastolique'] ?? '') ?></dd></div>
        </dl>
      </div>
    </section>

    <section class="card">
      <div class="card-head"><h2>M&eacute;dicaments prescrits</h2></div>
      <div class="card-body">
        <?php $medicaments = $ordonnance['medicaments'] ?? []; ?>
        <?php if (!$medicaments): ?>
          <p class="empty">Aucun m&eacute;dicament prescrit.</p>
        <?php else: ?>
          <div class="medicine-list">
            <table>
              <thead>
                <tr><th>M&eacute;dicament</th><th>Matin</th><th>Midi</th><th>Soir</th><th>Dur&eacute;e</th></tr>
              </thead>
              <tbody>
              <?php foreach ($medicaments as $medicament): ?>
                <tr>
                  <td><?= h($medicament['libelleMedicament'] ?? '') ?></td>
                  <td><?= h($medicament['doseMatin'] ?? '') ?></td>
                  <td><?= h($medicament['doseMidi'] ?? '') ?></td>
                  <td><?= h($medicament['doseSoir'] ?? '') ?></td>
                  <td><?= h($medicament['dureeJours'] ?? '') ?> jour(s)</td>
                </tr>
              <?php endforeach; ?>
              </tbody>
            </table>
          </div>
        <?php endif; ?>
      </div>
    </section>
  <?php endif; ?>
  <div class="actions">
    <a class="btn btn-secondary" href="fiche.php?id=<?= (int) ($patientId ?: 0) ?>">Retour &agrave; la fiche patient</a>
  </div>
</main>
</body>
</html>
