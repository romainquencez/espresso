<?php

require_once "config.php";

function get_db_connection(): PDO
{
    global $POSTGRES_HOST;
    global $POSTGRES_PORT;
    global $POSTGRES_DB;
    global $POSTGRES_USER;
    global $POSTGRES_PASSWORD;

    try {
        $dsn = "pgsql:host=" . $POSTGRES_HOST . ";port=" . $POSTGRES_PORT . ";dbname=" . $POSTGRES_DB . ";";

        // make a database connection
        return new PDO(
            $dsn,
            $POSTGRES_USER,
            $POSTGRES_PASSWORD,
            [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]
        );
    } catch (PDOException $e) {
        die($e->getMessage());
    }
}