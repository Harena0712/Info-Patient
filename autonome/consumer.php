<?php
require __DIR__ . '/vendor/autoload.php';
require __DIR__ . '/qr_functions.php';   // APP_URL, CDN_DIR, cheminQr(), genererQr()

use PhpAmqpLib\Connection\AMQPStreamConnection;
use PhpAmqpLib\Message\AMQPMessage;

const QUEUE = 'qrcode.generer';

$connection = new AMQPStreamConnection('localhost', 5672, 'guest', 'guest');
$channel = $connection->channel();
$channel->queue_declare(QUEUE, false, true, false, false);   // durable
$channel->basic_qos(null, 1, null);                          // un message à la fois

$callback = function (AMQPMessage $msg) {
    $donnees = json_decode($msg->getBody(), true);
    $id = $donnees['id'] ?? null;

    if (!is_int($id) || $id <= 0) {
        fwrite(STDERR, "[IGNORÉ] message invalide : " . $msg->getBody() . PHP_EOL);
        $msg->ack();                    // inutile de le renvoyer
        return;
    }

    try {
        if (!file_exists(cheminQr($id))) {
            genererQr($id);
            echo date('[H:i:s]') . " QR créé pour le patient $id" . PHP_EOL;
        }
        $msg->ack();                    // confirmé : RabbitMQ le retire de la file
    } catch (Throwable $e) {
        fwrite(STDERR, "[ERREUR] patient $id : " . $e->getMessage() . PHP_EOL);
        $msg->nack(false, false);       // rejeté sans réessai infini
    }
};

$channel->basic_consume(QUEUE, '', false, false, false, false, $callback);
echo "En attente de messages...\n";

while ($channel->is_consuming()) {
    $channel->wait();
}