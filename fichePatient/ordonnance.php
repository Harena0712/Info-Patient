<?php
require_once __DIR__ . '/api_client.php';

$patientId = filter_input(INPUT_GET, 'patientId', FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
$ordonnanceId = filter_input(INPUT_GET, 'id', FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
$ordonnance = ($patientId && $ordonnanceId) ? chargerOrdonnance($ordonnanceId) : null;

if ($patientId && $ordonnance && (int) ($ordonnance['idPatient'] ?? 0) !== $patientId) {
    $ordonnance = null;
}
$medicaments = $ordonnance['medicaments'] ?? null;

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
    .page { width: min(1080px, 100%); margin: 0 auto; }
    .breadcrumb { display: flex; align-items: center; justify-content: space-between; gap: 16px; margin-bottom: 18px; color: var(--muted); font-size: 14px; }
    .breadcrumb ol { display: flex; flex-wrap: wrap; gap: 8px; margin: 0; padding: 0; list-style: none; }
    .breadcrumb li + li::before { content: "/"; margin-right: 8px; color: #9aabad; }
    .breadcrumb [aria-current="page"] { color: var(--primary-dark); font-weight: 600; }
    .back-link { flex: 0 0 auto; display: inline-flex; align-items: center; gap: 8px; padding: 9px 14px; border: 1px solid var(--primary); border-radius: 8px; color: var(--primary-dark); font-weight: 600; }
    .back-link:hover { background: var(--primary-soft); text-decoration: none; }
    .page-heading { margin-bottom: 24px; }
    .eyebrow { margin: 0 0 6px; color: var(--primary); font-size: 13px; font-weight: 700; letter-spacing: .08em; text-transform: uppercase; }
    .page-heading h1 { margin: 0; font-size: clamp(26px, 4vw, 34px); }
    .page-subtitle { margin: 8px 0 0; color: var(--muted); }
    .prescription-id { display: inline-block; margin-top: 12px; padding: 5px 11px; border-radius: 999px; background: var(--primary-soft); color: var(--primary-dark); font-size: 13px; font-weight: 600; }
    .card { overflow: hidden; margin: 0 0 20px; border: 1px solid var(--line); border-radius: var(--radius); background: var(--surface); }
    .card-head { display: flex; align-items: center; justify-content: space-between; gap: 12px; padding: 18px 24px; border-bottom: 1px solid var(--line); }
    .card-head h2 { margin: 0; font-size: 18px; }
    .card-note { margin: 0; color: var(--muted); font-size: 13px; }
    .card-body { padding: 24px; }
    .details { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 12px; margin: 0; }
    .detail-item { min-width: 0; padding: 14px 16px; border: 1px solid var(--line); border-radius: 8px; background: #f7fafa; }
    .details dt { margin: 0 0 4px; color: var(--muted); font-size: 13px; font-weight: 600; }
    .details dd { margin: 0; overflow-wrap: anywhere; font-weight: 600; }
    .unit { color: var(--muted); font-size: 13px; font-weight: 500; }
    .vitals { grid-template-columns: repeat(3, minmax(0, 1fr)); }
    .medicine-list { overflow-x: auto; }
    table { width: 100%; min-width: 620px; border-collapse: collapse; }
    th, td { padding: 14px 16px; border-bottom: 1px solid var(--line); text-align: left; vertical-align: middle; }
    th { background: #f7fafa; color: var(--muted); font-size: 13px; font-weight: 600; }
    tbody tr:last-child td { border-bottom: 0; }
    tbody tr:hover { background: #f7fafa; }
    .empty { margin: 0; padding: 18px; border: 1px dashed var(--line); border-radius: 8px; color: var(--muted); text-align: center; }
    .error-card { padding: 20px 24px; border-color: #f1c4c0; background: var(--danger-soft); color: var(--danger); }
    .error-card h2 { margin: 0 0 6px; font-size: 18px; }
    .error-card p { margin: 0; }
    @media (max-width: 640px) {
      body { padding: 24px 14px; }
      .breadcrumb { align-items: flex-start; }
      .back-link { padding: 8px 10px; font-size: 13px; }
      .card-head, .card-body { padding: 18px; }
      .vitals { grid-template-columns: repeat(2, minmax(0, 1fr)); }
      .medicine-list { margin-right: -18px; padding-right: 18px; }
      th, td { padding: 12px; }
    }
    @media (max-width: 420px) {
      .breadcrumb { display: block; }
      .back-link { margin-top: 12px; }
      .details, .vitals { grid-template-columns: 1fr; }
      .card-head { align-items: flex-start; flex-direction: column; }
    }
  </style>
</head>
<body>
<main class="page">
  <nav class="breadcrumb" aria-label="Fil d’Ariane">
    <ol>
      <?php if ($patientId): ?>
        <li><a href="fiche.php?id=<?= (int) $patientId ?>">Fiche patient</a></li>
      <?php else: ?>
        <li>Fiche patient</li>
      <?php endif; ?>
      <li aria-current="page">Ordonnance</li>
    </ol>
    <?php if ($patientId): ?>
      <a class="back-link" href="fiche.php?id=<?= (int) $patientId ?>">&larr; Retour à la fiche</a>
    <?php endif; ?>
  </nav>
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
      <p class="page-subtitle"><?= valeurOuTiret(trim(($ordonnance['prenomPatient'] ?? '') . ' ' . ($ordonnance['nomPatient'] ?? ''))) ?> · <?= valeurOuTiret($ordonnance['dateHeure'] ?? null) ?></p>
      <span class="prescription-id">Ordonnance #<?= (int) ($ordonnance['id'] ?? 0) ?></span>
    </header>

    <section class="card">
      <div class="card-head">
        <h2>Consultation</h2>
        <p class="card-note">Patient, date et lieu du rendez-vous</p>
      </div>
      <div class="card-body">
        <dl class="details">
          <div class="detail-item"><dt>Patient</dt><dd><?= valeurOuTiret(trim(($ordonnance['prenomPatient'] ?? '') . ' ' . ($ordonnance['nomPatient'] ?? ''))) ?></dd></div>
          <div class="detail-item"><dt>Date et heure</dt><dd><?= valeurOuTiret($ordonnance['dateHeure'] ?? null) ?></dd></div>
          <div class="detail-item"><dt>Lieu</dt><dd><?= valeurOuTiret($ordonnance['emplacement'] ?? null) ?></dd></div>
          <div class="detail-item"><dt>M&eacute;decin</dt><dd><?= valeurOuTiret($ordonnance['nomDocteur'] ?? null) ?></dd></div>
        </dl>
      </div>
    </section>

    <section class="card">
      <div class="card-head">
        <h2>Constantes</h2>
        <p class="card-note">Mesures relevées pendant la consultation</p>
      </div>
      <div class="card-body">
        <dl class="details vitals">
          <div class="detail-item"><dt>Temp&eacute;rature</dt><dd><?= valeurOuTiret($ordonnance['temperature'] ?? null) ?> <span class="unit">&deg;C</span></dd></div>
          <div class="detail-item"><dt>Poids</dt><dd><?= valeurOuTiret($ordonnance['poids'] ?? null) ?> <span class="unit">kg</span></dd></div>
          <div class="detail-item"><dt>Pulsation</dt><dd><?= valeurOuTiret($ordonnance['pulsation'] ?? null) ?> <span class="unit">bpm</span></dd></div>
          <div class="detail-item"><dt>Tension systolique</dt><dd><?= valeurOuTiret($ordonnance['tensionSystolique'] ?? null) ?></dd></div>
          <div class="detail-item"><dt>Tension diastolique</dt><dd><?= valeurOuTiret($ordonnance['tensionDiastolique'] ?? null) ?></dd></div>
        </dl>
      </div>
    </section>

    <section class="card">
      <div class="card-head">
        <h2>M&eacute;dicaments prescrits</h2>
        <?php if (is_array($medicaments)): ?>
          <span class="card-note"><?= count($medicaments) ?> m&eacute;dicament<?= count($medicaments) === 1 ? '' : 's' ?></span>
        <?php endif; ?>
      </div>
      <div class="card-body">
        <?php if (!is_array($medicaments)): ?>
          <p class="error-card" role="alert">Impossible de charger la liste des m&eacute;dicaments.</p>
        <?php elseif (!$medicaments): ?>
          <p class="empty">Aucun m&eacute;dicament prescrit.</p>
        <?php else: ?>
          <div class="medicine-list">
            <table aria-label="Médicaments et posologie prescrits">
              <thead>
                <tr>
                  <th scope="col">M&eacute;dicament</th>
                  <th scope="col">Matin</th>
                  <th scope="col">Midi</th>
                  <th scope="col">Soir</th>
                  <th scope="col">Dur&eacute;e</th>
                </tr>
              </thead>
              <tbody>
              <?php foreach ($medicaments as $medicament): ?>
                <tr>
                  <td><?= valeurOuTiret($medicament['libelleMedicament'] ?? null) ?></td>
                  <td><?= valeurOuTiret($medicament['doseMatin'] ?? null) ?></td>
                  <td><?= valeurOuTiret($medicament['doseMidi'] ?? null) ?></td>
                  <td><?= valeurOuTiret($medicament['doseSoir'] ?? null) ?></td>
                  <td><?= valeurOuTiret($medicament['dureeJours'] ?? null) ?> jour(s)</td>
                </tr>
              <?php endforeach; ?>
              </tbody>
            </table>
          </div>
        <?php endif; ?>
      </div>
    </section>
  <?php endif; ?>
</main>
</body>
</html>
