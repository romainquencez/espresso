<?php

require_once "pdo.php";

function fetch(string $url): array {

    $items = [];
    foreach ($pie->get_items() as $item) {
        $enclosures = [];
        foreach ($item->get_enclosures() as $enclosure)
        {
            $enclosures[] = [
                'description' => $enclosure->get_description(),
                'credit' => $enclosure->get_credit(),
                'link' => $enclosure->get_link(),
                'height' => $enclosure->get_height(),
                'width' => $enclosure->get_width(),
            ];
        }
        $items[] = [
            'title' => $item->get_title(),
            'link' => $item->get_permalink(),
            'description' => $item->get_description(),
            'author' => $item->get_author()?->name,
            'guid' => $item->get_id(),
            'content' => $item->get_content(),
            'published_date' => $item->get_date('Y-m-d H:i:s'),
            'updated_date' => $item->get_updated_date(),
            'enclosures' => $enclosures,
        ];
    }

    $connection = get_db_connection();



    // création des items


    return [
        'title' => $pie->get_title(),
        'description' => $pie->get_description(),
        'link' => $pie->get_base(),
        'items' => $items,
    ];
}