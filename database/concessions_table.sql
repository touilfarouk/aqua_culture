-- Table pour les concessions disponibles (créées par les admins)
CREATE TABLE concessions_disponibles (
    id_concession INT AUTO_INCREMENT PRIMARY KEY,
    wilaya VARCHAR(100) NOT NULL,
    daira VARCHAR(100) NOT NULL,
    commune VARCHAR(100) NOT NULL,
    lieu_dit VARCHAR(200),
    
    -- Superficies
    superficie_terre DECIMAL(10,2) COMMENT 'Superficie à terre en hectares',
    superficie_mer DECIMAL(10,2) COMMENT 'Superficie en mer/plan d\'eau en hectares',
    
    -- Coordonnées géographiques (4 points du polygone)
    coordonnee_a VARCHAR(50) NOT NULL COMMENT 'Point A: latitude,longitude',
    coordonnee_b VARCHAR(50) NOT NULL COMMENT 'Point B: latitude,longitude',
    coordonnee_c VARCHAR(50) NOT NULL COMMENT 'Point C: latitude,longitude',
    coordonnee_d VARCHAR(50) NOT NULL COMMENT 'Point D: latitude,longitude',
    
    -- Informations complémentaires
    description TEXT COMMENT 'Description de la concession',
    statut ENUM('disponible', 'reservee', 'occupee', 'suspendue') DEFAULT 'disponible',
    
    -- Métadonnées
    created_by INT NOT NULL COMMENT 'ID de l\'admin qui a créé la concession',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Index et contraintes
    INDEX idx_statut (statut),
    INDEX idx_wilaya (wilaya),
    INDEX idx_commune (commune),
    INDEX idx_created_by (created_by),
    
    FOREIGN KEY (created_by) REFERENCES utilisateur(id_utilisateur)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insérer quelques concessions d'exemple
INSERT INTO concessions_disponibles (
    wilaya, daira, commune, lieu_dit, superficie_terre, superficie_mer,
    coordonnee_a, coordonnee_b, coordonnee_c, coordonnee_d,
    description, created_by
) VALUES 
(
    'Alger', 'Bordj El Kiffan', 'Bordj El Kiffan', 'Zone côtière Est',
    5.5, 12.0,
    '36.7538,3.0588', '36.7548,3.0598', '36.7528,3.0608', '36.7518,3.0578',
    'Zone marine idéale pour l\'élevage de poissons marins (dorade, loup)',
    1
),
(
    'Oran', 'Ain El Turck', 'Ain El Turck', 'Baie d\'Ain El Turck',
    3.2, 8.5,
    '35.7442,-0.7667', '35.7452,-0.7657', '35.7432,-0.7647', '35.7422,-0.7677',
    'Excellent site pour la conchyliculture (huîtres, moules)',
    1
),
(
    'Tipaza', 'Tipaza', 'Tipaza', 'Zone côtière Tipaza',
    7.8, 15.3,
    '36.5889,2.4467', '36.5899,2.4477', '36.5879,2.4487', '36.5869,2.4457',
    'Grande zone adaptée à l\'aquaculture intégrée',
    1
),
(
    'Mila', 'Beni Haroun', 'Beni Haroun', 'Barrage Beni Haroun',
    12.0, 0,
    '36.5167,6.3167', '36.5177,6.3177', '36.5157,6.3187', '36.5147,6.3157',
    'Zone d\'eau douce pour la pisciculture continentale (carpe, truite)',
    1
),
(
    'El Tarf', 'El Kala', 'El Kala', 'Lac Tonga',
    8.5, 0,
    '36.8833,8.4333', '36.8843,8.4343', '36.8823,8.4353', '36.8813,8.4323',
    'Lac naturel protégé, aquaculture écologique uniquement',
    1
);

-- Vue pour les concessions avec informations complètes
CREATE VIEW v_concessions_details AS
SELECT 
    c.*,
    u.nom as admin_nom,
    u.prenom as admin_prenom,
    CASE 
        WHEN c.superficie_terre > 0 AND c.superficie_mer > 0 THEN 'Mixte'
        WHEN c.superficie_mer > 0 THEN 'Marine'
        ELSE 'Terrestre'
    END as type_zone,
    (IFNULL(c.superficie_terre, 0) + IFNULL(c.superficie_mer, 0)) as superficie_totale
FROM concessions_disponibles c
LEFT JOIN utilisateur u ON c.created_by = u.id_utilisateur;

-- Index pour les recherches géographiques
CREATE INDEX idx_coordinates ON concessions_disponibles (coordonnee_a, coordonnee_b, coordonnee_c, coordonnee_d);

-- Trigger pour valider les coordonnées
DELIMITER $$
CREATE TRIGGER validate_coordinates_before_insert
BEFORE INSERT ON concessions_disponibles
FOR EACH ROW
BEGIN
    -- Vérifier le format des coordonnées (latitude,longitude)
    IF NOT (NEW.coordonnee_a REGEXP '^-?[0-9]+\.?[0-9]*,-?[0-9]+\.?[0-9]*$' AND
            NEW.coordonnee_b REGEXP '^-?[0-9]+\.?[0-9]*,-?[0-9]+\.?[0-9]*$' AND
            NEW.coordonnee_c REGEXP '^-?[0-9]+\.?[0-9]*,-?[0-9]+\.?[0-9]*$' AND
            NEW.coordonnee_d REGEXP '^-?[0-9]+\.?[0-9]*,-?[0-9]+\.?[0-9]*$') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Format de coordonnées invalide. Utilisez: latitude,longitude';
    END IF;
END$$

CREATE TRIGGER validate_coordinates_before_update
BEFORE UPDATE ON concessions_disponibles
FOR EACH ROW
BEGIN
    -- Vérifier le format des coordonnées (latitude,longitude)
    IF NOT (NEW.coordonnee_a REGEXP '^-?[0-9]+\.?[0-9]*,-?[0-9]+\.?[0-9]*$' AND
            NEW.coordonnee_b REGEXP '^-?[0-9]+\.?[0-9]*,-?[0-9]+\.?[0-9]*$' AND
            NEW.coordonnee_c REGEXP '^-?[0-9]+\.?[0-9]*,-?[0-9]+\.?[0-9]*$' AND
            NEW.coordonnee_d REGEXP '^-?[0-9]+\.?[0-9]*,-?[0-9]+\.?[0-9]*$') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Format de coordonnées invalide. Utilisez: latitude,longitude';
    END IF;
END$$
DELIMITER ;

-- Table pour lier les demandes aux concessions
CREATE TABLE demande_concession_mapping (
    id_mapping INT AUTO_INCREMENT PRIMARY KEY,
    id_demande INT NOT NULL,
    id_concession INT NOT NULL,
    date_demande TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (id_demande) REFERENCES demande_concession(id_demande) ON DELETE CASCADE,
    FOREIGN KEY (id_concession) REFERENCES concessions_disponibles(id_concession) ON DELETE CASCADE,
    
    UNIQUE KEY unique_demande_concession (id_demande, id_concession)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
