<?php
/**
 * API Router for Concessions - MVC Pattern
 * Routes les requêtes vers le ConcessionController
 */

require_once __DIR__ . '/../controllers/ConcessionController.php';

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
$controller = new ConcessionController();

// Router les requêtes
$method = $_SERVER['REQUEST_METHOD'];
$path = $_SERVER['PATH_INFO'] ?? '';

try {
    switch ($method) {
        case 'GET':
            if ($path === '/map') {
                // GET /concessions/map - Données pour la carte
                $controller->getForMap();
            } elseif ($path === '/search') {
                // GET /concessions/search?q=query - Recherche
                $controller->search();
            } elseif ($path === '/statistics') {
                // GET /concessions/statistics - Statistiques
                $controller->statistics();
            } elseif (preg_match('/^\/(\d+)$/', $path, $matches)) {
                // GET /concessions/{id} - Une concession spécifique
                $controller->show($matches[1]);
            } else {
                // GET /concessions - Toutes les concessions
                $controller->index();
            }
            break;
            
        case 'POST':
            if ($path === '') {
                // POST /concessions - Créer une nouvelle concession
                $controller->store();
            } elseif (preg_match('/^\/(\d+)\/status$/', $path, $matches)) {
                // POST /concessions/{id}/status - Changer le statut
                $controller->updateStatus($matches[1]);
            } else {
                http_response_code(404);
                echo json_encode(['success' => false, 'error' => 'Endpoint non trouvé']);
            }
            break;
            
        case 'PUT':
            if (preg_match('/^\/(\d+)$/', $path, $matches)) {
                // PUT /concessions/{id} - Mettre à jour une concession
                $controller->update($matches[1]);
            } else {
                http_response_code(404);
                echo json_encode(['success' => false, 'error' => 'Endpoint non trouvé']);
            }
            break;
            
        case 'DELETE':
            if (preg_match('/^\/(\d+)$/', $path, $matches)) {
                // DELETE /concessions/{id} - Supprimer une concession
                $controller->destroy($matches[1]);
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
