-- Setup script for XAMPP/MySQL
-- Système de Gestion des Concessions Aquacoles - Algérie

-- Create database
CREATE DATABASE IF NOT EXISTS aquacole CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE aquacole;

-- Create user table (basic for now)
CREATE TABLE IF NOT EXISTS utilisateur (
    id_utilisateur INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100),
    email VARCHAR(150) UNIQUE,
    mot_de_passe VARCHAR(255),
    role ENUM('admin', 'user') DEFAULT 'user',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insert default admin user
INSERT INTO utilisateur (nom, prenom, email, role) VALUES 
('Admin', 'Système', 'admin@aquacole.dz', 'admin');

-- Create demandeur table
CREATE TABLE IF NOT EXISTS demandeur (
    id_demandeur INT AUTO_INCREMENT PRIMARY KEY,
    type_demandeur ENUM('physique', 'morale') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create personne_physique table
CREATE TABLE IF NOT EXISTS personne_physique (
    id_personne_physique INT AUTO_INCREMENT PRIMARY KEY,
    id_demandeur INT NOT NULL,
    civilite VARCHAR(10),
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    date_naissance DATE,
    lieu_naissance VARCHAR(100),
    adresse TEXT,
    ville VARCHAR(100),
    telephone VARCHAR(20),
    email VARCHAR(150),
    num_identite VARCHAR(50),
    
    FOREIGN KEY (id_demandeur) REFERENCES demandeur(id_demandeur) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create personne_morale table
CREATE TABLE IF NOT EXISTS personne_morale (
    id_personne_morale INT AUTO_INCREMENT PRIMARY KEY,
    id_demandeur INT NOT NULL,
    raison_sociale VARCHAR(200) NOT NULL,
    forme_juridique VARCHAR(50),
    registre_commerce VARCHAR(100),
    nif VARCHAR(50),
    adresse_siege TEXT,
    ville_siege VARCHAR(100),
    telephone_siege VARCHAR(20),
    email_siege VARCHAR(150),
    
    FOREIGN KEY (id_demandeur) REFERENCES demandeur(id_demandeur) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create type_aquaculture table
CREATE TABLE IF NOT EXISTS type_aquaculture (
    id_type INT AUTO_INCREMENT PRIMARY KEY,
    nom_type VARCHAR(100) NOT NULL,
    description TEXT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insert aquaculture types
INSERT INTO type_aquaculture (nom_type, description) VALUES 
('Pisciculture marine', 'Élevage de poissons en milieu marin'),
('Pisciculture continentale', 'Élevage de poissons en eau douce'),
('Conchyliculture', 'Élevage de coquillages (huîtres, moules)'),
('Carcinoculture', 'Élevage de crustacés (crevettes, crabes)'),
('Algoculture', 'Culture d\'algues marines');

-- Create demande_concession table
CREATE TABLE IF NOT EXISTS demande_concession (
    id_demande INT AUTO_INCREMENT PRIMARY KEY,
    id_demandeur INT NOT NULL,
    numero_demande VARCHAR(50) UNIQUE,
    denomination_projet VARCHAR(200) NOT NULL,
    statut_demande ENUM('brouillon', 'soumise', 'en_cours', 'approuvee', 'rejetee', 'suspendue') DEFAULT 'soumise',
    date_demande TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_traitement TIMESTAMP NULL,
    observations TEXT,
    
    FOREIGN KEY (id_demandeur) REFERENCES demandeur(id_demandeur) ON DELETE CASCADE,
    INDEX idx_statut (statut_demande),
    INDEX idx_date (date_demande)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create projet_aquaculture table
CREATE TABLE IF NOT EXISTS projet_aquaculture (
    id_projet INT AUTO_INCREMENT PRIMARY KEY,
    id_demande INT NOT NULL,
    id_type_aquaculture INT,
    description_technique TEXT,
    capacite_production DECIMAL(10,2),
    unite_production VARCHAR(20),
    investissement_prevu DECIMAL(15,2),
    emplois_crees INT,
    duree_concession_demandee INT DEFAULT 10,
    
    FOREIGN KEY (id_demande) REFERENCES demande_concession(id_demande) ON DELETE CASCADE,
    FOREIGN KEY (id_type_aquaculture) REFERENCES type_aquaculture(id_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create document table
CREATE TABLE IF NOT EXISTS document (
    id_document INT AUTO_INCREMENT PRIMARY KEY,
    id_demande INT NOT NULL,
    type_document VARCHAR(50),
    nom_fichier VARCHAR(255) NOT NULL,
    chemin_fichier VARCHAR(500) NOT NULL,
    taille_fichier INT,
    type_mime VARCHAR(100),
    date_upload TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (id_demande) REFERENCES demande_concession(id_demande) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table pour les concessions disponibles (créées par les admins)
CREATE TABLE IF NOT EXISTS concessions_disponibles (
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

-- Table pour lier les demandes aux concessions
CREATE TABLE IF NOT EXISTS demande_concession_mapping (
    id_mapping INT AUTO_INCREMENT PRIMARY KEY,
    id_demande INT NOT NULL,
    id_concession INT NOT NULL,
    date_demande TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (id_demande) REFERENCES demande_concession(id_demande) ON DELETE CASCADE,
    FOREIGN KEY (id_concession) REFERENCES concessions_disponibles(id_concession) ON DELETE CASCADE,
    
    UNIQUE KEY unique_demande_concession (id_demande, id_concession)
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

-- Trigger pour générer automatiquement le numéro de demande
DELIMITER $$
CREATE TRIGGER generate_numero_demande 
BEFORE INSERT ON demande_concession
FOR EACH ROW
BEGIN
    IF NEW.numero_demande = '' OR NEW.numero_demande IS NULL THEN
        SET NEW.numero_demande = CONCAT('AQ', YEAR(NOW()), LPAD(NEW.id_demande, 6, '0'));
    END IF;
END$$
DELIMITER ;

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
