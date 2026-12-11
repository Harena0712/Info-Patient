<?php
require_once __DIR__ . '/vendor/autoload.php';

use Endroid\QrCode\Builder\Builder;
use Endroid\QrCode\Encoding\Encoding;
use Endroid\QrCode\ErrorCorrectionLevel;
use Endroid\QrCode\Writer\PngWriter;

// ---------- Configuration ----------
const APP_URL = 'http://192.168.1.185:8080/InfoPatien';
const FICHE_URL = 'http://192.168.1.185:8090';   // vérifie l'IP avec hostname -I
const CDN_DIR   = '/usr/local/cdn/patient';
// -----------------------------------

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

    $png = (new Builder(
        writer: new PngWriter(),
        // data: FICHE_URL . "/fiche.php?id=$id",
        data: APP_URL . "/patient/$id",
        encoding: new Encoding('UTF-8'),
        errorCorrectionLevel: ErrorCorrectionLevel::Medium,
        size: 400,
        margin: 10
    ))->build()->getString();

    $image = imagecreatefromstring($png);
    if ($image === false) {
        throw new RuntimeException("Conversion impossible pour $id");
    }

    // Fichier temporaire puis renommage : Apache ne sert jamais un fichier à moitié écrit
    $temporaire = $fichier . '.tmp';
    imagejpeg($image, $temporaire, 100);
    imagedestroy($image);
    rename($temporaire, $fichier);
}