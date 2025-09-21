<?php
/**
 * Concession Controller - MVC Pattern
 * Gestion des concessions aquacoles
 */

require_once __DIR__ . '/../models/ConcessionModel.php';
require_once __DIR__ . '/../config/Config.php';

class ConcessionController {
    private $model;
    
    public function __construct() {
        $this->model = new ConcessionModel();
    }
    
    /**
     * API: Obtenir toutes les concessions
     */
    public function index() {
        try {
            $filters = [];
            
            // Filtres depuis les paramètres GET
            if (isset($_GET['statut'])) {
                $filters['statut'] = $_GET['statut'];
            }
            
            if (isset($_GET['wilaya'])) {
                $filters['wilaya'] = $_GET['wilaya'];
            }
            
            if (isset($_GET['disponible'])) {
                $filters['disponible'] = filter_var($_GET['disponible'], FILTER_VALIDATE_BOOLEAN);
            }
            
            // Pagination
            $filters['limit'] = isset($_GET['limit']) ? min(intval($_GET['limit']), Config::MAX_PAGE_SIZE) : Config::DEFAULT_PAGE_SIZE;
            $filters['offset'] = isset($_GET['offset']) ? intval($_GET['offset']) : 0;
            
            $concessions = $this->model->getAll($filters);
            
            $this->jsonResponse([
                'success' => true,
                'data' => $concessions,
                'pagination' => [
                    'limit' => $filters['limit'],
                    'offset' => $filters['offset']
                ]
            ]);
            
        } catch (Exception $e) {
            $this->jsonError('Erreur lors de la récupération des concessions: ' . $e->getMessage());
        }
    }
    
    /**
     * API: Obtenir une concession par ID
     */
    public function show($id) {
        try {
            $concession = $this->model->getById($id);
            
            if (!$concession) {
                $this->jsonError('Concession non trouvée', 404);
                return;
            }
            
            $this->jsonResponse([
                'success' => true,
                'data' => $concession
            ]);
            
        } catch (Exception $e) {
            $this->jsonError('Erreur lors de la récupération de la concession: ' . $e->getMessage());
        }
    }
    
    /**
     * API: Créer une nouvelle concession (Admin)
     */
    public function store() {
        try {
            $input = $this->getJsonInput();
            
            // Validation des champs obligatoires
            $required = ['wilaya', 'daira', 'commune', 'coordonnee_a', 'coordonnee_b', 'coordonnee_c', 'coordonnee_d'];
            $this->validateRequired($input, $required);
            
            // Validation des coordonnées
            if (!$this->model->validateCoordinates(
                $input['coordonnee_a'], 
                $input['coordonnee_b'], 
                $input['coordonnee_c'], 
                $input['coordonnee_d']
            )) {
                $this->jsonError('Coordonnées géographiques invalides', 400);
                return;
            }
            
            // TODO: Vérifier que l'utilisateur est admin
            $input['created_by'] = 1; // Temporaire - à remplacer par l'ID de l'utilisateur connecté
            
            $id = $this->model->create($input);
            
            if ($id) {
                $concession = $this->model->getById($id);
                $this->jsonResponse([
                    'success' => true,
                    'message' => 'Concession créée avec succès',
                    'data' => $concession
                ], 201);
            } else {
                $this->jsonError('Erreur lors de la création de la concession');
            }
            
        } catch (Exception $e) {
            $this->jsonError('Erreur lors de la création: ' . $e->getMessage());
        }
    }
    
    /**
     * API: Mettre à jour une concession
     */
    public function update($id) {
        try {
            $input = $this->getJsonInput();
            
            // Vérifier que la concession existe
            $existing = $this->model->getById($id);
            if (!$existing) {
                $this->jsonError('Concession non trouvée', 404);
                return;
            }
            
            // Validation des coordonnées si elles sont modifiées
            if (isset($input['coordonnee_a']) || isset($input['coordonnee_b']) || 
                isset($input['coordonnee_c']) || isset($input['coordonnee_d'])) {
                
                $coordA = $input['coordonnee_a'] ?? $existing['coordonnee_a'];
                $coordB = $input['coordonnee_b'] ?? $existing['coordonnee_b'];
                $coordC = $input['coordonnee_c'] ?? $existing['coordonnee_c'];
                $coordD = $input['coordonnee_d'] ?? $existing['coordonnee_d'];
                
                if (!$this->model->validateCoordinates($coordA, $coordB, $coordC, $coordD)) {
                    $this->jsonError('Coordonnées géographiques invalides', 400);
                    return;
                }
            }
            
            $result = $this->model->update($id, $input);
            
            if ($result) {
                $concession = $this->model->getById($id);
                $this->jsonResponse([
                    'success' => true,
                    'message' => 'Concession mise à jour avec succès',
                    'data' => $concession
                ]);
            } else {
                $this->jsonError('Erreur lors de la mise à jour');
            }
            
        } catch (Exception $e) {
            $this->jsonError('Erreur lors de la mise à jour: ' . $e->getMessage());
        }
    }
    
    /**
     * API: Supprimer une concession
     */
    public function destroy($id) {
        try {
            $existing = $this->model->getById($id);
            if (!$existing) {
                $this->jsonError('Concession non trouvée', 404);
                return;
            }
            
            $result = $this->model->delete($id);
            
            if ($result) {
                $this->jsonResponse([
                    'success' => true,
                    'message' => 'Concession supprimée avec succès'
                ]);
            } else {
                $this->jsonError('Erreur lors de la suppression');
            }
            
        } catch (Exception $e) {
            $this->jsonError('Erreur lors de la suppression: ' . $e->getMessage());
        }
    }
    
    /**
     * API: Obtenir les concessions pour la carte
     */
    public function getForMap() {
        try {
            $statut = $_GET['statut'] ?? 'disponible';
            $concessions = $this->model->getForMap($statut);
            
            $this->jsonResponse([
                'success' => true,
                'data' => $concessions
            ]);
            
        } catch (Exception $e) {
            $this->jsonError('Erreur lors de la récupération des données de carte: ' . $e->getMessage());
        }
    }
    
    /**
     * API: Rechercher des concessions
     */
    public function search() {
        try {
            $query = $_GET['q'] ?? '';
            
            if (empty($query)) {
                $this->jsonError('Paramètre de recherche requis', 400);
                return;
            }
            
            $filters = [];
            if (isset($_GET['statut'])) {
                $filters['statut'] = $_GET['statut'];
            }
            
            $concessions = $this->model->search($query, $filters);
            
            $this->jsonResponse([
                'success' => true,
                'data' => $concessions
            ]);
            
        } catch (Exception $e) {
            $this->jsonError('Erreur lors de la recherche: ' . $e->getMessage());
        }
    }
    
    /**
     * API: Obtenir les statistiques
     */
    public function statistics() {
        try {
            $stats = $this->model->getStatistics();
            
            $this->jsonResponse([
                'success' => true,
                'data' => $stats
            ]);
            
        } catch (Exception $e) {
            $this->jsonError('Erreur lors de la récupération des statistiques: ' . $e->getMessage());
        }
    }
    
    /**
     * API: Changer le statut d'une concession
     */
    public function updateStatus($id) {
        try {
            $input = $this->getJsonInput();
            
            if (!isset($input['statut'])) {
                $this->jsonError('Statut requis', 400);
                return;
            }
            
            $validStatuts = ['disponible', 'reservee', 'occupee', 'suspendue'];
            if (!in_array($input['statut'], $validStatuts)) {
                $this->jsonError('Statut invalide', 400);
                return;
            }
            
            $result = $this->model->updateStatus($id, $input['statut']);
            
            if ($result) {
                $concession = $this->model->getById($id);
                $this->jsonResponse([
                    'success' => true,
                    'message' => 'Statut mis à jour avec succès',
                    'data' => $concession
                ]);
            } else {
                $this->jsonError('Erreur lors de la mise à jour du statut');
            }
            
        } catch (Exception $e) {
            $this->jsonError('Erreur lors de la mise à jour du statut: ' . $e->getMessage());
        }
    }
    
    // Méthodes utilitaires
    
    private function getJsonInput() {
        $input = json_decode(file_get_contents('php://input'), true);
        if (json_last_error() !== JSON_ERROR_NONE) {
            throw new Exception('JSON invalide');
        }
        return $input ?: [];
    }
    
    private function validateRequired($data, $required) {
        $missing = [];
        foreach ($required as $field) {
            if (!isset($data[$field]) || empty(trim($data[$field]))) {
                $missing[] = $field;
            }
        }
        
        if (!empty($missing)) {
            throw new Exception('Champs obligatoires manquants: ' . implode(', ', $missing));
        }
    }
    
    private function jsonResponse($data, $status = 200) {
        http_response_code($status);
        header('Content-Type: application/json; charset=utf-8');
        header('Access-Control-Allow-Origin: *');
        header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
        header('Access-Control-Allow-Headers: Content-Type, Authorization');
        
        echo json_encode($data, JSON_UNESCAPED_UNICODE);
        exit;
    }
    
    private function jsonError($message, $status = 400) {
        $this->jsonResponse([
            'success' => false,
            'error' => $message
        ], $status);
    }
}
?>
