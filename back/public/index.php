<?php
use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;
use Psr\Http\Server\RequestHandlerInterface as RequestHandler;
use Slim\Factory\AppFactory;

declare(strict_types=1);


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
    $response->getBody()->write(json_encode(['name' => 'Hello World']));
    return $response;
});

// Run application
$app->run();