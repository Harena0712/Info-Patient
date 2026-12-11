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
    body { font-family: sans-serif; max-width: 640px; margin: 1rem auto; padding: 0 1rem; }
    dt { font-weight: bold; margin-top: .5rem; }
    dd { margin: 0; }
    .ordonnance { border: 1px solid #ccc; border-radius: 6px; padding: .75rem; margin: .75rem 0; }
    .ordonnance-link { display: block; color: inherit; text-decoration: none; }
    .ordonnance-link:hover { border-color: #555; background: #f7f7f7; }
    .ordonnance-link:focus-visible { outline: 3px solid #0f766e; outline-offset: 2px; }
    .erreur { color: #b00020; }
    .muted { color: #666; }
    .qrcode { display: block; width: min(220px, 100%); height: auto; margin: .75rem 0 1.5rem; }
  </style>
</head>
<body>
<?php if (!$patient): ?>
  <p class="erreur"><?= $id ? 'Patient introuvable.' : 'Identifiant invalide.' ?></p>
<?php else: ?>
  <h1>Fiche patient</h1>
  <dl>
    <dt>Nom</dt><dd><?= h($patient['nom'] ?? '') ?></dd>
    <dt>Prénom</dt><dd><?= h($patient['prenom'] ?? '') ?></dd>
    <dt>Sexe</dt><dd><?= h($patient['sexe'] ?? '') ?></dd>
    <dt>Date de naissance</dt><dd><?= h($patient['dateNaissance'] ?? '') ?></dd>
  </dl>

  <h2>Code QR du patient</h2>
  <img class="qrcode"
     src="<?= h($urlQr) ?>"
     alt="Code QR de <?= h($patient['prenom'] ?? '') ?> <?= h($patient['nom'] ?? '') ?>">

  <h2>Ordonnances</h2>
  <?php if ($ordonnances === null): ?>
    <p class="erreur">Impossible de charger les ordonnances pour le moment.</p>
  <?php elseif (!$ordonnances): ?>
    <p>Aucune ordonnance.</p>
  <?php else: foreach ($ordonnances as $o): ?>
    <a class="ordonnance ordonnance-link" href="ordonnance.php?patientId=<?= (int) $id ?>&amp;id=<?= (int) ($o['id'] ?? 0) ?>">
      <strong><?= h($o['dateHeure'] ?? '') ?></strong>
      <p class="muted">
        <?= h($o['emplacement'] ?? '') ?> · Dr <?= h($o['nomDocteur'] ?? '') ?>
      </p>
      <span>Consulter le d&eacute;tail &rarr;</span>
    </a>
  <?php endforeach; endif; ?>
<?php endif; ?>
</body>
</html>