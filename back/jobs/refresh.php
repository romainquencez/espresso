<?php

require_once __DIR__ . '/../helpers/config.php';
require_once __DIR__ . '/../helpers/pdo.php';
require __DIR__ . '/../vendor/autoload.php';

// vérification du dossier de cache
global $SIMPLEPIE_CACHE;
if (!file_exists($SIMPLEPIE_CACHE)) {
    mkdir($SIMPLEPIE_CACHE, 0777, true);
}

// désactive les messages warning deprecated
error_reporting(E_ALL ^ E_DEPRECATED);

// on récupère une connection à la bdd
$connection = get_db_connection();

// requête qui liste les flux actifs
$statement = $connection->prepare("SELECT id, feed_url FROM feed WHERE active IS TRUE ORDER BY created_at");
$statement->execute();
$feeds = $statement->fetchAll();

// requête de mise à jour d'un flux
$feedUpdateStatement = $connection->prepare(
    'UPDATE feed SET site_url = :site_url, title = :title, description = :description WHERE id = :id'
);
// requête de suppression des items d'un flux
$itemDeleteStatement = $connection->prepare("DELETE FROM item WHERE feed_id = :feed_id");

// requête de création d'un item
$itemCreateStatement = $connection->prepare("
    INSERT INTO item(feed_id, permalink, title, description, content, guid, copyright, published_date, updated_date)
    VALUES (:feed_id, :permalink, :title, :description, :content, :guid, :copyright, :published_date, :updated_date)
    RETURNING id
");
$enclosureCreateStatement = $connection->prepare("
    INSERT INTO enclosure(item_id, description, credit, link, width, height)
    VALUES (:item_id, :description, :credit, :link, :width, :height)
");

foreach ($feeds as $feed) {
    echo $feed["feed_url"] . "\n";

    $pie = new SimplePie();
    $pie->set_feed_url($feed["feed_url"]);
    $pie->set_cache_location($SIMPLEPIE_CACHE);
    $pie->enable_cache();
    $pie->init();
    $pie->handle_content_type();

    // maj du feed
    $feedUpdateStatement->execute([
        ':id' => $feed["id"],
        ':site_url' => $pie->get_base(),
        ':title' => strip_tags($pie->get_title()),
        ':description' => strip_tags($pie->get_description()),
    ]);

    // suppression des items et enclosures du feed
    $itemDeleteStatement->execute(['feed_id' => $feed["id"]]);

    // création des nouveaux items
    foreach ($pie->get_items() as $item) {
        $itemCreateStatement->execute([
            ':feed_id' => $feed["id"],
            ':permalink' => $item->get_permalink(),
            ':title' => strip_tags($item->get_title()),
            ':description' => strip_tags($item->get_description()),
            ':content' => strip_tags($item->get_content()),
            ':guid' => $item->get_id(),
            ':copyright' => strip_tags($item->get_copyright()),
            ':published_date' => $item->get_date('Y-m-d H:i:s'),
            ':updated_date' => $item->get_updated_date(),
        ]);
        $itemCreated = $itemCreateStatement->fetch();

        // création des enclosures de l'item
        foreach ($item->get_enclosures() ?? [] as $enclosure)
        {
            $enclosureCreateStatement->execute([
                ':item_id' => $itemCreated["id"],
                ':description' => strip_tags($enclosure->get_description()),
                ':credit' => strip_tags($enclosure->get_credit()),
                ':link' => $enclosure->get_link(),
                ':width' => $enclosure->get_width(),
                ':height' => $enclosure->get_height(),
            ]);
        }
    }
}
