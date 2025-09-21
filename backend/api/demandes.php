<?php
/**
 * API Router for Demandes - MVC Pattern
 * Routes les requêtes vers le DemandeConcessionController
 */

require_once __DIR__ . '/../controllers/DemandeConcessionController.php';

// Headers CORS
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

// Gérer les requêtes OPTIONS (preflight)
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

// Initialiser le contrôleur
$controller = new DemandeConcessionController();

// Router les requêtes
$method = $_SERVER['REQUEST_METHOD'];
$path = $_SERVER['PATH_INFO'] ?? '';

try {
    switch ($method) {
        case 'GET':
            if (preg_match('/^\/(\d+)$/', $path, $matches)) {
                // GET /demandes/{id} - Une demande spécifique
                $controller->show($matches[1]);
            } else {
                // GET /demandes - Toutes les demandes
                $controller->index();
            }
            break;
            
        case 'POST':
            if ($path === '') {
                // POST /demandes - Créer une nouvelle demande
                $controller->store();
            } else {
                http_response_code(404);
                echo json_encode(['success' => false, 'error' => 'Endpoint non trouvé']);
            }
            break;
            
        default:
            http_response_code(405);
            echo json_encode(['success' => false, 'error' => 'Méthode non autorisée']);
            break;
    }
    
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'error' => 'Erreur serveur: ' . $e->getMessage()
    ]);
}
?>
