<?php
const API_URL = 'http://localhost:8080/InfoPatien/api/fiche-patient';

function h($valeur): string
{
    return htmlspecialchars((string) ($valeur ?? ''), ENT_QUOTES, 'UTF-8');
}

/** Appelle l'API Java et renvoie le patient, ou null s'il est introuvable. */
function chargerPatient(int $id): ?array
{
    $ch = curl_init(API_URL . '?id=' . $id);
    curl_setopt_array($ch, [
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_TIMEOUT        => 5,
        CURLOPT_HTTPHEADER     => ['Accept: application/json'],
    ]);
    $reponse = curl_exec($ch);
    $code    = curl_getinfo($ch, CURLINFO_HTTP_CODE);

    if ($reponse === false || $code !== 200) {
        return null;
    }
    $patient = json_decode($reponse, true);
    return (is_array($patient) && isset($patient['id'])) ? $patient : null;
}

// L'id vient de l'URL scannée : on le valide avant tout
$id = filter_input(INPUT_GET, 'id', FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
$patient = $id ? chargerPatient($id) : null;

if (!$patient) {
    http_response_code($id ? 404 : 400);
}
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
    table { border-collapse: collapse; width: 100%; margin-top: .5rem; }
    th, td { border: 1px solid #ddd; padding: .3rem .5rem; text-align: left; }
    .erreur { color: #b00020; }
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

  <h2>Ordonnances</h2>
  <?php $ordonnances = $patient['ordonnances'] ?? []; ?>
  <?php if (!$ordonnances): ?>
    <p>Aucune ordonnance.</p>
  <?php else: foreach ($ordonnances as $o): ?>
    <div class="ordonnance">
      <strong><?= h($o['date'] ?? '') ?></strong>
      — <?= h($o['emplacement'] ?? '') ?> — Dr <?= h($o['docteur'] ?? '') ?>
      <p>
        Température : <?= h($o['temperature'] ?? '') ?> °C ·
        Poids : <?= h($o['poids'] ?? '') ?> kg ·
        Pulsation : <?= h($o['pulsation'] ?? '') ?> ·
        Tension : <?= h($o['tension'] ?? '') ?>
      </p>
      <table>
        <tr><th>Médicament</th><th>Posologie</th><th>Durée</th></tr>
        <?php foreach (($o['medicaments'] ?? []) as $m): ?>
          <tr>
            <td><?= h($m['libelle'] ?? '') ?></td>
            <td><?= h($m['posologie'] ?? '') ?></td>
            <td><?= h($m['dureeJours'] ?? '') ?> jour(s)</td>
          </tr>
        <?php endforeach; ?>
      </table>
    </div>
  <?php endforeach; endif; ?>
<?php endif; ?>
</body>
</html>