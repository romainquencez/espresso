<?php
require_once __DIR__ . '/../helpers/pdo.php';

/**
 * Retourne la liste des feeds.
 * @return array
 */
function getFeeds(): array
{
    $connection = get_db_connection();
    $statement = $connection->prepare("
        SELECT
            f.id,
            f.site_url,
            f.title,
            f.description
        FROM feed f
        WHERE f.active IS TRUE
        ORDER BY f.title
    ");
    $statement->execute();
    return $statement->fetchAll();
}