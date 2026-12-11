<?php
require __DIR__ . '/qr_functions.php';

const API_IDS_URL = 'http://localhost:8080/InfoPatien/api/QRcode-patient';

$force = in_array('--force', $argv, true);   // --force : régénère aussi les QR existants

/** Appelle l'API Java et renvoie la liste des ids de patients. */
function recupererIds(): array
{
    $ch = curl_init(API_IDS_URL);
    curl_setopt_array($ch, [
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_TIMEOUT        => 10,
        CURLOPT_HTTPHEADER     => ['Accept: application/json'],
    ]);
    $reponse = curl_exec($ch);
    $code    = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    $erreur  = curl_error($ch);

    if ($reponse === false || $code !== 200) {
        throw new RuntimeException("Appel API impossible (HTTP $code) $erreur");
    }

    $donnees = json_decode($reponse, true);
    if (!is_array($donnees)) {
        throw new RuntimeException(
            'Réponse API invalide. Début de la réponse : ' . substr($reponse, 0, 300)
        );
    }

    // Accepte [1,2,3] ou [{"id":1},{"id":2}]
    $ids = [];
    foreach ($donnees as $element) {
        $id = is_array($element) ? ($element['id'] ?? null) : $element;
        if ($id !== null && ctype_digit((string) $id)) {
            $ids[] = (int) $id;
        }
    }
    return array_values(array_unique($ids));
}

try {
    $ids = recupererIds();
} catch (Throwable $e) {
    fwrite(STDERR, '[ERREUR] ' . $e->getMessage() . PHP_EOL);
    exit(1);
}

$crees = 0;
$existants = 0;
$echecs = 0;

foreach ($ids as $id) {
    if (!$force && file_exists(cheminQr($id))) {
        $existants++;
        continue;
    }
    try {
        genererQr($id);
        echo "[OK] QR créé pour le patient $id" . PHP_EOL;
        $crees++;
    } catch (Throwable $e) {
        fwrite(STDERR, "[ERREUR] patient $id : " . $e->getMessage() . PHP_EOL);
        $echecs++;
    }
}

echo sprintf(
    "Terminé : %d créé(s), %d déjà présent(s), %d échec(s), %d patient(s) au total.\n",
    $crees, $existants, $echecs, count($ids)
);
exit($echecs > 0 ? 1 : 0);