<?php
// Wird nur im Docker-Image als config/system/additional.php verwendet (Coolify).
// Zugangsdaten kommen aus Umgebungsvariablen, nie aus dem Repo.

$env = static fn (string $k, ?string $d = null): ?string => ($v = getenv($k)) !== false && $v !== '' ? $v : $d;

if ($env('TYPO3_DB_HOST')) {
    $GLOBALS['TYPO3_CONF_VARS']['DB']['Connections']['Default'] = array_merge(
        $GLOBALS['TYPO3_CONF_VARS']['DB']['Connections']['Default'] ?? [],
        [
            'host' => $env('TYPO3_DB_HOST'),
            'port' => (int)$env('TYPO3_DB_PORT', '3306'),
            'dbname' => $env('TYPO3_DB_NAME'),
            'user' => $env('TYPO3_DB_USERNAME'),
            'password' => $env('TYPO3_DB_PASSWORD'),
            'driver' => 'mysqli',
            'charset' => 'utf8mb4',
        ]
    );
}

// Hinter Traefik: HTTPS und Besucher-IP korrekt erkennen
$GLOBALS['TYPO3_CONF_VARS']['SYS']['reverseProxyIP'] = '*';
$GLOBALS['TYPO3_CONF_VARS']['SYS']['reverseProxySSL'] = '*';
$GLOBALS['TYPO3_CONF_VARS']['SYS']['reverseProxyHeaderMultiValue'] = 'first';

if ($env('TYPO3_TRUSTED_HOSTS')) {
    $GLOBALS['TYPO3_CONF_VARS']['SYS']['trustedHostsPattern'] = $env('TYPO3_TRUSTED_HOSTS');
}
// Container-Healthcheck ruft http://127.0.0.1/ auf – lokal immer erlauben
$pattern = $GLOBALS['TYPO3_CONF_VARS']['SYS']['trustedHostsPattern'] ?? '';
if ($pattern !== '' && $pattern !== '.*') {
    $GLOBALS['TYPO3_CONF_VARS']['SYS']['trustedHostsPattern'] = '(?:' . $pattern . ')|localhost|127\.0\.0\.1';
}

// Bildverarbeitung im Container
$GLOBALS['TYPO3_CONF_VARS']['GFX']['processor'] = 'ImageMagick';
$GLOBALS['TYPO3_CONF_VARS']['GFX']['processor_path'] = '/usr/bin/';

$GLOBALS['TYPO3_CONF_VARS']['SYS']['displayErrors'] = 0;
