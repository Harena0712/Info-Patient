<?php
require __DIR__ . '/vendor/autoload.php';

use Endroid\QrCode\Builder\Builder;
use Endroid\QrCode\Encoding\Encoding;
use Endroid\QrCode\ErrorCorrectionLevel;
use Endroid\QrCode\Writer\PngWriter;

// ---------- Configuration ----------
// const API_URL  = 'http://localhost:8080/InfoPatien/api/QRcode-patient';
const APP_URL = 'http://192.168.1.185:8080/InfoPatien';
const CDN_DIR  = '/usr/local/cdn/patient';
// -----------------------------------

/** Appelle l'API et renvoie un tableau d'ids. */
// function recupererIds(): array
// {
//     $ch = curl_init(API_URL);
//     curl_setopt_array($ch, [
//         CURLOPT_RETURNTRANSFER => true,
//         CURLOPT_TIMEOUT        => 10,
//         CURLOPT_HTTPHEADER     => ['Accept: application/json'],
//     ]);
//     $reponse = curl_exec($ch);
//     $code    = curl_getinfo($ch, CURLINFO_HTTP_CODE);
//     $erreur  = curl_error($ch);
//     curl_close($ch);

//     if ($reponse === false || $code !== 200) {
//         throw new RuntimeException("Appel API impossible (HTTP $code) $erreur");
//     }

//     $donnees = json_decode($reponse, true);
//     if (!is_array($donnees)) {
//         throw new RuntimeException(
//             'Réponse API invalide. Début de la réponse : ' . substr($reponse, 0, 300)
//         );
//     }

//     // Accepte [1,2,3] ou [{"id":1},{"id":2}]
//     $ids = [];
//     foreach ($donnees as $element) {
//         $id = is_array($element) ? ($element['id'] ?? null) : $element;
//         if ($id !== null && ctype_digit((string) $id)) {
//             $ids[] = (int) $id;
//         }
//     }
//     return array_unique($ids);
// }

function cheminQr(int $id): string
{
    return CDN_DIR . "/$id/qrcode/$id-qrcode.jpeg";
}

/** Génère le QR en JPEG et l'écrit dans le CDN. */
function genererQr(int $id): void
{
    $fichier = cheminQr($id);
    $dossier = dirname($fichier);

    if (!is_dir($dossier) && !mkdir($dossier, 0755, true) && !is_dir($dossier)) {
        throw new RuntimeException("Impossible de créer $dossier");
    }

    // 1. QR en PNG (en mémoire)
    $png = (new Builder(
        writer: new PngWriter(),
        data: APP_URL . "/patient/$id",
        encoding: new Encoding('UTF-8'),
        errorCorrectionLevel: ErrorCorrectionLevel::Medium,
        size: 400,
        margin: 10
    ))->build()->getString();

    // 2. Conversion en JPEG (qualité maximale pour garder les bords nets)
    $image = imagecreatefromstring($png);
    if ($image === false) {
        throw new RuntimeException("Conversion impossible pour $id");
    }

    // 3. Écriture dans un fichier temporaire puis renommage :
    //    Apache ne sert jamais un fichier à moitié écrit.
    $temporaire = $fichier . '.tmp';
    imagejpeg($image, $temporaire, 100);
    imagedestroy($image);
    rename($temporaire, $fichier);
}

// ---------- Programme principal ----------
// try {
//     $ids = recupererIds();
// } catch (Throwable $e) {
//     fwrite(STDERR, '[ERREUR] ' . $e->getMessage() . PHP_EOL);
//     exit(1);
// }

// $crees = 0;
// $existants = 0;
// $echecs = 0;

// foreach ($ids as $id) {
//     if (file_exists(cheminQr($id))) {
//         $existants++;
//         continue;
//     }
//     try {
//         genererQr($id);
//         echo "[OK] QR créé pour le patient $id" . PHP_EOL;
//         $crees++;
//     } catch (Throwable $e) {
//         fwrite(STDERR, "[ERREUR] patient $id : " . $e->getMessage() . PHP_EOL);
//         $echecs++;
//     }
// }

// echo sprintf(
//     "Terminé : %d créé(s), %d déjà présent(s), %d échec(s), %d patient(s) au total.\n",
//     $crees, $existants, $echecs, count($ids)
// );
// exit($echecs > 0 ? 1 : 0);