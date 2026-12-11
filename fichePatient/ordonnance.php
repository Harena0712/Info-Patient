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
    body { font-family: sans-serif; max-width: 760px; margin: 1rem auto; padding: 0 1rem; color: #15292f; }
    .card { border: 1px solid #dce5e8; border-radius: 8px; padding: 1rem; margin: 1rem 0; }
    dt { font-weight: bold; margin-top: .65rem; }
    dd { margin: 0; }
    table { border-collapse: collapse; width: 100%; margin-top: .5rem; }
    th, td { border: 1px solid #ddd; padding: .55rem; text-align: left; }
    .btn { display: inline-block; padding: .65rem 1rem; border: 1px solid #0f766e; border-radius: 6px; background: #0f766e; color: #fff; text-decoration: none; font-weight: 600; }
    .btn:hover { background: #0a5851; }
    .erreur { color: #b00020; }
  </style>
</head>
<body>
<?php if (!$ordonnance): ?>
  <h1>Ordonnance introuvable</h1>
  <p class="erreur">Impossible de charger cette ordonnance.</p>
<?php else: ?>
  <h1>D&eacute;tail de l'ordonnance</h1>
  <section class="card">
    <dl>
      <dt>Patient</dt>
      <dd><?= h($ordonnance['prenomPatient'] ?? '') ?> <?= h($ordonnance['nomPatient'] ?? '') ?></dd>
      <dt>Date et heure</dt><dd><?= h($ordonnance['dateHeure'] ?? '') ?></dd>
      <dt>Emplacement</dt><dd><?= h($ordonnance['emplacement'] ?? '') ?></dd>
      <dt>M&eacute;decin</dt><dd><?= h($ordonnance['nomDocteur'] ?? '') ?></dd>
    </dl>
  </section>

  <section class="card">
    <h2>Constantes</h2>
    <dl>
      <dt>Temp&eacute;rature</dt><dd><?= h($ordonnance['temperature'] ?? '') ?> &deg;C</dd>
      <dt>Poids</dt><dd><?= h($ordonnance['poids'] ?? '') ?> kg</dd>
      <dt>Pulsation</dt><dd><?= h($ordonnance['pulsation'] ?? '') ?></dd>
      <dt>Tension systolique</dt><dd><?= h($ordonnance['tensionSystolique'] ?? '') ?></dd>
      <dt>Tension diastolique</dt><dd><?= h($ordonnance['tensionDiastolique'] ?? '') ?></dd>
    </dl>
  </section>

  <section class="card">
    <h2>M&eacute;dicaments prescrits</h2>
    <?php $medicaments = $ordonnance['medicaments'] ?? []; ?>
    <?php if (!$medicaments): ?>
      <p>Aucun m&eacute;dicament prescrit.</p>
    <?php else: ?>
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
    <?php endif; ?>
  </section>
<?php endif; ?>

<a class="btn" href="fiche.php?id=<?= (int) ($patientId ?: 0) ?>">Retour &agrave; la fiche patient</a>
</body>
</html>
