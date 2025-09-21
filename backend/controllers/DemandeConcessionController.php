<?php
/**
 * Demande Concession Controller - MVC Pattern
 * Gestion des demandes de concession aquacole
 */

require_once __DIR__ . '/../models/ConcessionModel.php';
require_once __DIR__ . '/../config/Config.php';
require_once __DIR__ . '/../config/Database.php';

class DemandeConcessionController {
    private $db;
    private $concessionModel;
    
    public function __construct() {
        $this->db = Database::getInstance()->getConnection();
        $this->concessionModel = new ConcessionModel();
    }
    
    /**
     * API: Créer une nouvelle demande de concession
     */
    public function store() {
        try {
            // Récupérer les données du formulaire
            $input = $_POST;
            
            // Validation des champs obligatoires
            $required = ['type_demandeur', 'denomination_projet', 'concession_id'];
            $this->validateRequired($input, $required);
            
            // Vérifier que la concession existe et est disponible
            $concession = $this->concessionModel->getById($input['concession_id']);
            if (!$concession || $concession['statut'] !== 'disponible') {
                $this->jsonError('Concession non disponible', 400);
                return;
            }
            
            $this->db->beginTransaction();
            
            // Créer le demandeur
            $id_demandeur = $this->createDemandeur($input);
            
            // Créer la demande de concession
            $id_demande = $this->createDemandeConcession($id_demandeur, $input);
            
            // Lier la demande à la concession
            $this->linkDemandeToConsession($id_demande, $input['concession_id']);
            
            // Gérer les fichiers uploadés
            if (!empty($_FILES)) {
                $this->handleFileUploads($id_demande);
            }
            
            // Marquer la concession comme réservée
            $this->concessionModel->updateStatus($input['concession_id'], 'reservee');
            
            $this->db->commit();
            
            $this->jsonResponse([
                'success' => true,
                'message' => 'Demande soumise avec succès',
                'data' => [
                    'id_demande' => $id_demande,
                    'id_demandeur' => $id_demandeur
                ]
            ], 201);
            
        } catch (Exception $e) {
            $this->db->rollback();
            $this->jsonError('Erreur lors de la création de la demande: ' . $e->getMessage());
        }
    }
    
    /**
     * Créer un demandeur
     */
    private function createDemandeur($input) {
        $sql = "INSERT INTO demandeur (type_demandeur) VALUES (?)";
        $stmt = $this->db->prepare($sql);
        $stmt->execute([$input['type_demandeur']]);
        
        $id_demandeur = $this->db->lastInsertId();
        
        // Créer les détails selon le type
        if ($input['type_demandeur'] === 'physique') {
            $this->createPersonnePhysique($id_demandeur, $input);
        } else {
            $this->createPersonneMorale($id_demandeur, $input);
        }
        
        return $id_demandeur;
    }
    
    /**
     * Créer une personne physique
     */
    private function createPersonnePhysique($id_demandeur, $input) {
        $sql = "INSERT INTO personne_physique (
            id_demandeur, civilite, nom, prenom, date_naissance, lieu_naissance,
            adresse, ville, telephone, email, num_identite
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        $stmt = $this->db->prepare($sql);
        $result = $stmt->execute([
            $id_demandeur,
            $input['civilite'],
            $input['nom'],
            $input['prenom'],
            $input['date_naissance'],
            $input['lieu_naissance'],
            $input['adresse'],
            $input['ville'],
            $input['telephone'],
            $input['email'],
            $input['num_identite']
        ]);
        
        if (!$result) {
            throw new Exception("Erreur lors de la création de la personne physique");
        }
    }
    
    /**
     * Créer une personne morale
     */
    private function createPersonneMorale($id_demandeur, $input) {
        $sql = "INSERT INTO personne_morale (
            id_demandeur, raison_sociale, forme_juridique, registre_commerce, nif,
            adresse_siege, ville_siege, telephone_siege, email_siege
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        $stmt = $this->db->prepare($sql);
        $result = $stmt->execute([
            $id_demandeur,
            $input['raison_sociale'],
            $input['forme_juridique'],
            $input['registre_commerce'],
            $input['nif'],
            $input['adresse_siege'],
            $input['ville_siege'],
            $input['telephone_siege'],
            $input['email_siege']
        ]);
        
        if (!$result) {
            throw new Exception("Erreur lors de la création de la personne morale");
        }
    }
    
    /**
     * Créer une demande de concession
     */
    private function createDemandeConcession($id_demandeur, $input) {
        $sql = "INSERT INTO demande_concession (
            id_demandeur, denomination_projet, numero_demande
        ) VALUES (?, ?, '')";
        
        $stmt = $this->db->prepare($sql);
        $stmt->execute([$id_demandeur, $input['denomination_projet']]);
        
        $id_demande = $this->db->lastInsertId();
        
        // Ajouter les détails du projet si fournis
        if (!empty($input['type_aquaculture'])) {
            $this->createProjetAquaculture($id_demande, $input);
        }
        
        return $id_demande;
    }
    
    /**
     * Créer les détails du projet aquaculture
     */
    private function createProjetAquaculture($id_demande, $input) {
        // D'abord, obtenir l'ID du type d'aquaculture
        $sql = "SELECT id_type FROM type_aquaculture WHERE nom_type LIKE ? LIMIT 1";
        $stmt = $this->db->prepare($sql);
        $stmt->execute(['%' . $input['type_aquaculture'] . '%']);
        $type = $stmt->fetch();
        
        $id_type_aquaculture = $type ? $type['id_type'] : 1; // Valeur par défaut
        
        $sql = "INSERT INTO projet_aquaculture (
            id_demande, id_type_aquaculture, description_technique, 
            capacite_production, unite_production, investissement_prevu, 
            emplois_crees, duree_concession_demandee
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        
        $stmt = $this->db->prepare($sql);
        $stmt->execute([
            $id_demande,
            $id_type_aquaculture,
            $input['description_technique'] ?? null,
            $input['capacite_production'] ?? null,
            $input['unite_production'] ?? null,
            $input['investissement_prevu'] ?? null,
            $input['emplois_crees'] ?? null,
            $input['duree_concession'] ?? 10
        ]);
    }
    
    /**
     * Lier la demande à la concession
     */
    private function linkDemandeToConsession($id_demande, $id_concession) {
        $sql = "INSERT INTO demande_concession_mapping (id_demande, id_concession) VALUES (?, ?)";
        $stmt = $this->db->prepare($sql);
        $stmt->execute([$id_demande, $id_concession]);
    }
    
    /**
     * Gérer les fichiers uploadés
     */
    private function handleFileUploads($id_demande) {
        $uploadPath = Config::getUploadPath();
        
        foreach ($_FILES as $key => $file) {
            if (is_array($file['name'])) {
                // Fichiers multiples
                for ($i = 0; $i < count($file['name']); $i++) {
                    if ($file['error'][$i] === UPLOAD_ERR_OK) {
                        $this->saveUploadedFile($id_demande, [
                            'name' => $file['name'][$i],
                            'tmp_name' => $file['tmp_name'][$i],
                            'size' => $file['size'][$i],
                            'type' => $file['type'][$i]
                        ], $uploadPath);
                    }
                }
            } else {
                // Fichier unique
                if ($file['error'] === UPLOAD_ERR_OK) {
                    $this->saveUploadedFile($id_demande, $file, $uploadPath);
                }
            }
        }
    }
    
    /**
     * Sauvegarder un fichier uploadé
     */
    private function saveUploadedFile($id_demande, $file, $uploadPath) {
        // Générer un nom de fichier unique
        $extension = pathinfo($file['name'], PATHINFO_EXTENSION);
        $filename = uniqid() . '_' . time() . '.' . $extension;
        $filepath = $uploadPath . $filename;
        
        // Déplacer le fichier
        if (move_uploaded_file($file['tmp_name'], $filepath)) {
            // Enregistrer en base de données
            $sql = "INSERT INTO document (
                id_demande, type_document, nom_fichier, chemin_fichier, 
                taille_fichier, type_mime
            ) VALUES (?, ?, ?, ?, ?, ?)";
            
            $stmt = $this->db->prepare($sql);
            $stmt->execute([
                $id_demande,
                'autre', // Type générique
                $file['name'],
                $filepath,
                $file['size'],
                $file['type']
            ]);
        } else {
            throw new Exception("Erreur lors de l'upload du fichier: " . $file['name']);
        }
    }
    
    /**
     * API: Obtenir les demandes
     */
    public function index() {
        try {
            $sql = "SELECT d.*, dem.type_demandeur,
                           CASE 
                               WHEN dem.type_demandeur = 'physique' THEN CONCAT(pp.prenom, ' ', pp.nom)
                               ELSE pm.raison_sociale
                           END as nom_demandeur,
                           c.wilaya, c.commune, c.lieu_dit
                    FROM demande_concession d
                    JOIN demandeur dem ON d.id_demandeur = dem.id_demandeur
                    LEFT JOIN personne_physique pp ON dem.id_demandeur = pp.id_demandeur
                    LEFT JOIN personne_morale pm ON dem.id_demandeur = pm.id_demandeur
                    LEFT JOIN demande_concession_mapping dcm ON d.id_demande = dcm.id_demande
                    LEFT JOIN concessions_disponibles c ON dcm.id_concession = c.id_concession
                    ORDER BY d.date_demande DESC";
            
            $stmt = $this->db->prepare($sql);
            $stmt->execute();
            $demandes = $stmt->fetchAll();
            
            $this->jsonResponse([
                'success' => true,
                'data' => $demandes
            ]);
            
        } catch (Exception $e) {
            $this->jsonError('Erreur lors de la récupération des demandes: ' . $e->getMessage());
        }
    }
    
    /**
     * API: Obtenir une demande par ID
     */
    public function show($id) {
        try {
            $sql = "SELECT d.*, dem.type_demandeur,
                           CASE 
                               WHEN dem.type_demandeur = 'physique' THEN CONCAT(pp.prenom, ' ', pp.nom)
                               ELSE pm.raison_sociale
                           END as nom_demandeur,
                           pp.*, pm.*, pa.*, c.*
                    FROM demande_concession d
                    JOIN demandeur dem ON d.id_demandeur = dem.id_demandeur
                    LEFT JOIN personne_physique pp ON dem.id_demandeur = pp.id_demandeur
                    LEFT JOIN personne_morale pm ON dem.id_demandeur = pm.id_demandeur
                    LEFT JOIN projet_aquaculture pa ON d.id_demande = pa.id_demande
                    LEFT JOIN demande_concession_mapping dcm ON d.id_demande = dcm.id_demande
                    LEFT JOIN concessions_disponibles c ON dcm.id_concession = c.id_concession
                    WHERE d.id_demande = ?";
            
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$id]);
            $demande = $stmt->fetch();
            
            if (!$demande) {
                $this->jsonError('Demande non trouvée', 404);
                return;
            }
            
            // Obtenir les documents
            $sql = "SELECT * FROM document WHERE id_demande = ?";
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$id]);
            $demande['documents'] = $stmt->fetchAll();
            
            $this->jsonResponse([
                'success' => true,
                'data' => $demande
            ]);
            
        } catch (Exception $e) {
            $this->jsonError('Erreur lors de la récupération de la demande: ' . $e->getMessage());
        }
    }
    
    // Méthodes utilitaires
    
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
