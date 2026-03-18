<?php
declare(strict_types=1);

use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;
use Psr\Http\Server\RequestHandlerInterface as RequestHandler;
use Slim\Factory\AppFactory;

require_once __DIR__ . '/../../vendor/autoload.php';
require_once __DIR__ . '/../../helpers/pdo.php';
require __DIR__ . '/../../queries/feeds.php';
require __DIR__ . '/../../queries/items.php';

// Instantiate app
$app = AppFactory::create();

$app->setBasePath('/api');

// Add Error Handling Middleware
$app->addErrorMiddleware(true, false, false);

// Add JSON response middleware
$app->add(function (Request $request, RequestHandler $handler) {
    // Proceed with the next middleware
    $response = $handler->handle($request);
    // Modify the response after the application has processed the request
    return $response->withHeader('Content-Type', 'application/json');
});

// Add CORS response middleware
$app->add(function (Request $request, RequestHandler $handler) {
    // Proceed with the next middleware
    $response = $handler->handle($request);
    return $response
        ->withHeader('Access-Control-Allow-Origin', '*')
        ->withHeader('Access-Control-Allow-Headers', 'X-Requested-With, Content-Type, Accept, Origin, Authorization')
        ->withHeader('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, PATCH, OPTIONS');
});

// Add route callbacks
$app->get('/timeline', function (Request $request, Response $response, array $args) {
    $results = getItemsTimeline();
    $items = [];
    foreach ($results as $result) {
        $items[] = [
            'id' => $result['id'],
            'feed_id' => $result['feed_id'],
            'feed_title' => $result['feed_title'],
            'permalink' => $result['permalink'],
            'title' => $result['title'],
            'description' => $result['description'],
            'copyright' => $result['copyright'],
            'enclosures' => $result['enclosures'] ? json_decode($result['enclosures']) : [],
            'published_date' => $result['published_date'],
            'updated_date' => $result['updated_date']
        ];
    }
    $response->getBody()->write(json_encode($items));
    return $response;
});

$app->get('/feeds', function (Request $request, Response $response, array $args) {
    $results = getFeeds();
    $feeds = [];
    foreach ($results as $result) {
        $feeds[] = [
            'id' => $result['id'],
            'siteUrl' => $result['site_url'],
            'title' => $result['title'],
            'description' => $result['description']
        ];
    }
    $response->getBody()->write(json_encode($feeds));
    return $response;
});

// Run application
$app->run();
