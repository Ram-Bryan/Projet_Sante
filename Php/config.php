<?php
$apiUrl = getenv('SANTE_API_URL');

return [
    'cdn_url' => getenv('SANTE_CDN_URL') ?: '/cdn',
    'api_url' => rtrim($apiUrl ?: 'http://localhost:8080/Projet_Sante/api', '/'),
];