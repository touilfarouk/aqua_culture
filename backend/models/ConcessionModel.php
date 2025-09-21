<?php
/**
 * Concession Model - MVC Pattern
 * Gestion des concessions aquacoles disponibles
 */

require_once __DIR__ . '/../config/Database.php';

class ConcessionModel {
    private $db;
    private $table = 'concessions_disponibles';
    
    public function __construct() {
        $this->db = Database::getInstance()->getConnection();
    }
    
    /**
     * Créer une nouvelle concession disponible (Admin)
     */
    public function create($data) {
        $sql = "INSERT INTO {$this->table} (
            wilaya, daira, commune, lieu_dit, superficie_terre, superficie_mer,
            coordonnee_a, coordonnee_b, coordonnee_c, coordonnee_d,
            description, statut, created_by
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        $stmt = $this->db->prepare($sql);
        $result = $stmt->execute([
            $data['wilaya'],
            $data['daira'],
            $data['commune'],
            $data['lieu_dit'] ?? null,
            $data['superficie_terre'] ?? null,
            $data['superficie_mer'] ?? null,
            $data['coordonnee_a'],
            $data['coordonnee_b'],
            $data['coordonnee_c'],
            $data['coordonnee_d'],
            $data['description'] ?? null,
            $data['statut'] ?? 'disponible',
            $data['created_by']
        ]);
        
        if ($result) {
            return $this->db->lastInsertId();
        }
        
        return false;
    }
    
    /**
     * Obtenir toutes les concessions avec filtres
     */
    public function getAll($filters = []) {
        $sql = "SELECT c.*, u.nom as created_by_name 
                FROM {$this->table} c
                LEFT JOIN utilisateur u ON c.created_by = u.id_utilisateur";
        
        $conditions = [];
        $params = [];
        
        if (isset($filters['statut'])) {
            $conditions[] = "c.statut = ?";
            $params[] = $filters['statut'];
        }
        
        if (isset($filters['wilaya'])) {
            $conditions[] = "c.wilaya = ?";
            $params[] = $filters['wilaya'];
        }
        
        if (isset($filters['disponible']) && $filters['disponible']) {
            $conditions[] = "c.statut = 'disponible'";
        }
        
        if (!empty($conditions)) {
            $sql .= " WHERE " . implode(" AND ", $conditions);
        }
        
        $sql .= " ORDER BY c.created_at DESC";
        
        // Pagination
        if (isset($filters['limit'])) {
            $sql .= " LIMIT " . intval($filters['limit']);
            if (isset($filters['offset'])) {
                $sql .= " OFFSET " . intval($filters['offset']);
            }
        }
        
        $stmt = $this->db->prepare($sql);
        $stmt->execute($params);
        
        return $stmt->fetchAll();
    }
    
    /**
     * Obtenir une concession par ID
     */
    public function getById($id) {
        $sql = "SELECT c.*, u.nom as created_by_name 
                FROM {$this->table} c
                LEFT JOIN utilisateur u ON c.created_by = u.id_utilisateur
                WHERE c.id_concession = ?";
        
        $stmt = $this->db->prepare($sql);
        $stmt->execute([$id]);
        
        return $stmt->fetch();
    }
    
    /**
     * Obtenir les concessions pour la carte (avec coordonnées)
     */
    public function getForMap($statut = 'disponible') {
        $sql = "SELECT id_concession, wilaya, commune, lieu_dit, 
                       superficie_terre, superficie_mer, description, statut,
                       coordonnee_a, coordonnee_b, coordonnee_c, coordonnee_d
                FROM {$this->table} 
                WHERE statut = ? 
                AND coordonnee_a IS NOT NULL 
                AND coordonnee_b IS NOT NULL 
                AND coordonnee_c IS NOT NULL 
                AND coordonnee_d IS NOT NULL
                ORDER BY wilaya, commune";
        
        $stmt = $this->db->prepare($sql);
        $stmt->execute([$statut]);
        
        $concessions = $stmt->fetchAll();
        
        // Calculer le centre de chaque polygone pour l'affichage du marker
        foreach ($concessions as &$concession) {
            $concession['center'] = $this->calculatePolygonCenter([
                $this->parseCoordinate($concession['coordonnee_a']),
                $this->parseCoordinate($concession['coordonnee_b']),
                $this->parseCoordinate($concession['coordonnee_c']),
                $this->parseCoordinate($concession['coordonnee_d'])
            ]);
        }
        
        return $concessions;
    }
    
    /**
     * Mettre à jour une concession
     */
    public function update($id, $data) {
        $fields = [];
        $params = [];
        
        $allowedFields = [
            'wilaya', 'daira', 'commune', 'lieu_dit', 'superficie_terre', 'superficie_mer',
            'coordonnee_a', 'coordonnee_b', 'coordonnee_c', 'coordonnee_d',
            'description', 'statut'
        ];
        
        foreach ($allowedFields as $field) {
            if (isset($data[$field])) {
                $fields[] = "$field = ?";
                $params[] = $data[$field];
            }
        }
        
        if (empty($fields)) {
            return false;
        }
        
        $params[] = $id;
        $sql = "UPDATE {$this->table} SET " . implode(', ', $fields) . " WHERE id_concession = ?";
        
        $stmt = $this->db->prepare($sql);
        return $stmt->execute($params);
    }
    
    /**
     * Changer le statut d'une concession
     */
    public function updateStatus($id, $statut) {
        $sql = "UPDATE {$this->table} SET statut = ? WHERE id_concession = ?";
        $stmt = $this->db->prepare($sql);
        return $stmt->execute([$statut, $id]);
    }
    
    /**
     * Supprimer une concession
     */
    public function delete($id) {
        $sql = "DELETE FROM {$this->table} WHERE id_concession = ?";
        $stmt = $this->db->prepare($sql);
        return $stmt->execute([$id]);
    }
    
    /**
     * Rechercher des concessions
     */
    public function search($query, $filters = []) {
        $sql = "SELECT c.*, u.nom as created_by_name 
                FROM {$this->table} c
                LEFT JOIN utilisateur u ON c.created_by = u.id_utilisateur
                WHERE (c.wilaya LIKE ? OR c.commune LIKE ? OR c.lieu_dit LIKE ? OR c.description LIKE ?)";
        
        $searchTerm = "%$query%";
        $params = [$searchTerm, $searchTerm, $searchTerm, $searchTerm];
        
        if (isset($filters['statut'])) {
            $sql .= " AND c.statut = ?";
            $params[] = $filters['statut'];
        }
        
        $sql .= " ORDER BY c.created_at DESC LIMIT 50";
        
        $stmt = $this->db->prepare($sql);
        $stmt->execute($params);
        
        return $stmt->fetchAll();
    }
    
    /**
     * Obtenir les statistiques des concessions
     */
    public function getStatistics() {
        $stats = [];
        
        // Total des concessions
        $sql = "SELECT COUNT(*) as total FROM {$this->table}";
        $stmt = $this->db->prepare($sql);
        $stmt->execute();
        $stats['total'] = $stmt->fetch()['total'];
        
        // Par statut
        $sql = "SELECT statut, COUNT(*) as count FROM {$this->table} GROUP BY statut";
        $stmt = $this->db->prepare($sql);
        $stmt->execute();
        $statuts = $stmt->fetchAll();
        
        foreach ($statuts as $statut) {
            $stats['par_statut'][$statut['statut']] = $statut['count'];
        }
        
        // Par wilaya
        $sql = "SELECT wilaya, COUNT(*) as count FROM {$this->table} GROUP BY wilaya ORDER BY count DESC LIMIT 10";
        $stmt = $this->db->prepare($sql);
        $stmt->execute();
        $stats['par_wilaya'] = $stmt->fetchAll();
        
        // Superficie totale
        $sql = "SELECT 
                    SUM(superficie_terre) as superficie_terre_totale,
                    SUM(superficie_mer) as superficie_mer_totale
                FROM {$this->table} 
                WHERE statut = 'disponible'";
        $stmt = $this->db->prepare($sql);
        $stmt->execute();
        $superficie = $stmt->fetch();
        $stats['superficie_disponible'] = $superficie;
        
        return $stats;
    }
    
    /**
     * Calculer le centre d'un polygone
     */
    private function calculatePolygonCenter($coordinates) {
        $lat = 0;
        $lng = 0;
        $count = count($coordinates);
        
        foreach ($coordinates as $coord) {
            $lat += $coord['lat'];
            $lng += $coord['lng'];
        }
        
        return [
            'lat' => $lat / $count,
            'lng' => $lng / $count
        ];
    }
    
    /**
     * Parser une coordonnée au format "lat,lng"
     */
    private function parseCoordinate($coordinate) {
        $parts = explode(',', $coordinate);
        return [
            'lat' => floatval(trim($parts[0])),
            'lng' => floatval(trim($parts[1]))
        ];
    }
    
    /**
     * Valider les coordonnées
     */
    public function validateCoordinates($coordA, $coordB, $coordC, $coordD) {
        $coordinates = [$coordA, $coordB, $coordC, $coordD];
        
        foreach ($coordinates as $coord) {
            if (!preg_match('/^-?\d+\.?\d*,-?\d+\.?\d*$/', $coord)) {
                return false;
            }
            
            $parts = explode(',', $coord);
            $lat = floatval($parts[0]);
            $lng = floatval($parts[1]);
            
            // Vérifier que les coordonnées sont dans les limites de l'Algérie
            if ($lat < 18.9 || $lat > 37.1 || $lng < -8.7 || $lng > 12.0) {
                return false;
            }
        }
        
        return true;
    }
}
?>
