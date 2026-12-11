<?php
require __DIR__ . '/qr_functions.php';

$ids = array_slice($argv, 1);
if (!$ids) {
    fwrite(STDERR, "Usage : php regenerer.php id1 id2 ...\n");
    exit(1);
}

foreach ($ids as $id) {
    if (!ctype_digit($id) || (int) $id <= 0) {
        fwrite(STDERR, "[IGNORÉ] id invalide : $id\n");
        continue;
    }
    try {
        genererQr((int) $id);
        echo "QR régénéré : $id\n";
    } catch (Throwable $e) {
        fwrite(STDERR, "[ERREUR] patient $id : " . $e->getMessage() . PHP_EOL);
    }
}

