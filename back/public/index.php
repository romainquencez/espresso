<?php
declare(strict_types=1);
use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;
use Psr\Http\Server\RequestHandlerInterface as RequestHandler;
use Slim\Factory\AppFactory;

require __DIR__ . '/../vendor/autoload.php';

// Instantiate app
$app = AppFactory::create();

//$app->setBasePath('/');

// Add Error Handling Middleware
$app->addErrorMiddleware(true, false, false);

// Add JSON response middleware
$jsonResponseMiddleware = function (Request $request, RequestHandler $handler) {
    // Proceed with the next middleware
    $response = $handler->handle($request);
    // Modify the response after the application has processed the request
    return $response->withHeader('Content-Type', 'application/json');
};
$app->add($jsonResponseMiddleware);

// Add route callbacks
$app->get('/', function (Request $request, Response $response, array $args) {
    $pie = new SimplePie();
    $pie->set_feed_url('https://www.lemonde.fr/rss/une.xml');
    $pie->set_cache_location('../cache');
    $pie->enable_cache();
    $pie->init();
    $pie->handle_content_type();
    $feed = [
        'title' => $pie->get_title(),
        'description' => $pie->get_description(),
        'link' => $pie->get_base(),
    ];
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
    $response->getBody()->write(json_encode([
        'feed' => $feed,
        'items' => $items
    ]));
    return $response;
});

// Run application
$app->run();