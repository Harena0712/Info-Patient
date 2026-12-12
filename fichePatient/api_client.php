<?php
const API_BASE_URL = 'http://localhost:8080/InfoPatien/api';

function h($valeur): string
{
    return htmlspecialchars((string) ($valeur ?? ''), ENT_QUOTES, 'UTF-8');
}

function valeurOuTiret($valeur): string
{
    if ($valeur === null || (is_string($valeur) && trim($valeur) === '')) {
        return '—';
    }

    return h($valeur);
}

function libelleSexe(?string $sexe): ?string
{
    return match (strtoupper(trim($sexe ?? ''))) {
        'M' => 'Masculin',
        'F' => 'Féminin',
        default => null, // valeurOuTiret affichera le tiret
    };
}
function appelerApi(string $endpoint, array $parametres = []): ?array
{
    $url = API_BASE_URL . '/' . $endpoint;
    if ($parametres) {
        $url .= '?' . http_build_query($parametres);
    }

    $ch = curl_init($url);
    if ($ch === false) {
        return null;
    }
    curl_setopt_array($ch, [
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_TIMEOUT        => 5,
        CURLOPT_HTTPHEADER     => ['Accept: application/json'],
    ]);

    $reponse = curl_exec($ch);
    $code = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);

    if ($reponse === false || $code !== 200) {
        return null;
    }

    $donnees = json_decode($reponse, true);
    return is_array($donnees) ? $donnees : null;
}

function chargerPatient(int $id): ?array
{
    $patient = appelerApi('fiche-patient', ['id' => $id]);
    return is_array($patient) && isset($patient['id']) ? $patient : null;
}

function chargerOrdonnances(int $patientId): ?array
{
    $ordonnances = appelerApi('ordonnances-patient', ['patientId' => $patientId]);
    if (!is_array($ordonnances)) {
        return null;
    }
    foreach ($ordonnances as $ordonnance) {
        if (!is_array($ordonnance) || !isset($ordonnance['id'])) {
            return null;
        }
    }
    return $ordonnances;
}

function chargerOrdonnance(int $id): ?array
{
    $ordonnance = appelerApi('ordonnance-detail', ['id' => $id]);
    return is_array($ordonnance) && isset($ordonnance['id']) ? $ordonnance : null;
}
