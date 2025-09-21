-- =====================================================================================
-- SYSTÈME DE GESTION DES CONCESSIONS AQUACOLES - ALGÉRIE
-- Base de données MySQL 5.7+ / MariaDB 10.2+
-- Version: 1.0 - Compatible toutes versions MySQL
-- Date: 2024
-- =====================================================================================

-- Configuration de la base de données
SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET AUTOCOMMIT = 0;
START TRANSACTION;
SET time_zone = "+00:00";

-- Création de la base de données (optionnel)
-- CREATE DATABASE IF NOT EXISTS aquaculture_algerie CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
-- USE aquaculture_algerie;

-- =====================================================================================
-- TABLES PRINCIPALES
-- =====================================================================================

-- Table des demandeurs (entité mère)
CREATE TABLE demandeur (
    id_demandeur INT AUTO_INCREMENT PRIMARY KEY,
    type_demandeur ENUM('physique', 'morale') NOT NULL,
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    statut_actif BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des personnes physiques
CREATE TABLE personne_physique (
    id_demandeur INT PRIMARY KEY,
    civilite ENUM('M.', 'Mme', 'Mlle') NOT NULL,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    date_naissance DATE NOT NULL,
    lieu_naissance VARCHAR(100) NOT NULL,
    adresse TEXT NOT NULL,
    code_postal VARCHAR(10),
    ville VARCHAR(100) NOT NULL,
    pays VARCHAR(50) DEFAULT 'Algérie',
    telephone VARCHAR(20) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    num_identite VARCHAR(50) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (id_demandeur) REFERENCES demandeur(id_demandeur) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des personnes morales
CREATE TABLE personne_morale (
    id_demandeur INT PRIMARY KEY,
    raison_sociale VARCHAR(200) NOT NULL,
    forme_juridique ENUM('SARL', 'EURL', 'SA', 'SNC', 'SCS', 'SCA', 'GIE', 'Coopérative', 'Autre') NOT NULL,
    registre_commerce VARCHAR(50) NOT NULL UNIQUE,
    nif VARCHAR(50) NOT NULL UNIQUE,
    adresse_siege TEXT NOT NULL,
    code_postal_siege VARCHAR(10),
    ville_siege VARCHAR(100) NOT NULL,
    pays_siege VARCHAR(50) DEFAULT 'Algérie',
    telephone_siege VARCHAR(20) NOT NULL,
    email_siege VARCHAR(100) NOT NULL,
    capital_social DECIMAL(15,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (id_demandeur) REFERENCES demandeur(id_demandeur) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des représentants légaux
CREATE TABLE representant_legal (
    id_representant INT AUTO_INCREMENT PRIMARY KEY,
    id_personne_morale INT NOT NULL,
    civilite ENUM('M.', 'Mme') NOT NULL,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    fonction VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    telephone VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (id_personne_morale) REFERENCES personne_morale(id_demandeur) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des types d'aquaculture
CREATE TABLE type_aquaculture (
    id_type INT AUTO_INCREMENT PRIMARY KEY,
    nom_type VARCHAR(100) NOT NULL,
    description TEXT,
    milieu_elevage ENUM('eau_mer', 'eau_douce', 'eau_saumatre') NOT NULL,
    actif BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des demandes de concession (CORRIGÉE)
CREATE TABLE demande_concession (
    id_demande INT AUTO_INCREMENT PRIMARY KEY,
    id_demandeur INT NOT NULL,
    numero_demande VARCHAR(50) UNIQUE NOT NULL,
    denomination_projet VARCHAR(200) NOT NULL,
    date_demande DATE NOT NULL,
    statut_demande ENUM('brouillon', 'soumise', 'en_cours', 'approuvee', 'rejetee', 'suspendue') DEFAULT 'brouillon',
    date_soumission TIMESTAMP NULL,
    date_derniere_modification TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    commentaires_admin TEXT,
    motif_rejet TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (id_demandeur) REFERENCES demandeur(id_demandeur)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table de localisation des projets
CREATE TABLE localisation_projet (
    id_localisation INT AUTO_INCREMENT PRIMARY KEY,
    id_demande INT NOT NULL UNIQUE,
    wilaya VARCHAR(100) NOT NULL,
    daira VARCHAR(100) NOT NULL,
    commune VARCHAR(100) NOT NULL,
    lieu_dit VARCHAR(200),
    superficie_terre DECIMAL(10,2),
    superficie_mer DECIMAL(10,2),
    coordonnee_a VARCHAR(50),
    coordonnee_b VARCHAR(50),
    coordonnee_c VARCHAR(50),
    coordonnee_d VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (id_demande) REFERENCES demande_concession(id_demande) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des projets aquaculture
CREATE TABLE projet_aquaculture (
    id_projet INT AUTO_INCREMENT PRIMARY KEY,
    id_demande INT NOT NULL,
    id_type_aquaculture INT NOT NULL,
    description_technique TEXT,
    capacite_production DECIMAL(10,2),
    unite_production VARCHAR(50),
    investissement_prevu DECIMAL(15,2),
    emplois_crees INT,
    duree_concession_demandee INT,
    date_debut_prevue DATE,
    date_fin_prevue DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (id_demande) REFERENCES demande_concession(id_demande) ON DELETE CASCADE,
    FOREIGN KEY (id_type_aquaculture) REFERENCES type_aquaculture(id_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des zones aquacoles
CREATE TABLE zone_aquacole (
    id_zone INT AUTO_INCREMENT PRIMARY KEY,
    nom_zone VARCHAR(200) NOT NULL,
    type_zone ENUM('marine', 'freshwater', 'brackish') NOT NULL,
    wilaya VARCHAR(100) NOT NULL,
    commune VARCHAR(100) NOT NULL,
    superficie_totale DECIMAL(10,2),
    superficie_disponible DECIMAL(10,2),
    coordonnees_centre VARCHAR(50),
    statut_zone ENUM('disponible', 'partiellement_occupee', 'occupee', 'reservee') DEFAULT 'disponible',
    description TEXT,
    conditions_particulieres TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des utilisateurs (administrateurs/évaluateurs)
CREATE TABLE utilisateur (
    id_utilisateur INT AUTO_INCREMENT PRIMARY KEY,
    nom_utilisateur VARCHAR(100) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    mot_de_passe_hash VARCHAR(255) NOT NULL,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    role ENUM('admin', 'evaluateur', 'gestionnaire') NOT NULL,
    departement VARCHAR(100),
    telephone VARCHAR(20),
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    derniere_connexion TIMESTAMP NULL,
    actif BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des documents
CREATE TABLE document (
    id_document INT AUTO_INCREMENT PRIMARY KEY,
    id_demande INT NOT NULL,
    type_document ENUM('identite', 'registre_commerce', 'etude_technique', 'plan_financement', 'autre') NOT NULL,
    nom_fichier VARCHAR(255) NOT NULL,
    chemin_fichier VARCHAR(500) NOT NULL,
    taille_fichier BIGINT,
    type_mime VARCHAR(100),
    date_upload TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    obligatoire BOOLEAN DEFAULT FALSE,
    valide BOOLEAN NULL,
    commentaire_validation TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (id_demande) REFERENCES demande_concession(id_demande) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des évaluations
CREATE TABLE evaluation (
    id_evaluation INT AUTO_INCREMENT PRIMARY KEY,
    id_demande INT NOT NULL,
    id_evaluateur INT NOT NULL,
    date_evaluation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    score_technique DECIMAL(4,2),
    score_economique DECIMAL(4,2),
    score_environnemental DECIMAL(4,2),
    score_total DECIMAL(4,2),
    recommandation ENUM('approuver', 'rejeter', 'demander_complements') NOT NULL,
    commentaires TEXT,
    conditions_particulieres TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (id_demande) REFERENCES demande_concession(id_demande),
    FOREIGN KEY (id_evaluateur) REFERENCES utilisateur(id_utilisateur)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des concessions accordées
CREATE TABLE concession_accordee (
    id_concession INT AUTO_INCREMENT PRIMARY KEY,
    id_demande INT NOT NULL UNIQUE,
    id_zone INT NOT NULL,
    numero_concession VARCHAR(50) UNIQUE NOT NULL,
    date_attribution DATE NOT NULL,
    date_debut DATE NOT NULL,
    date_fin DATE NOT NULL,
    superficie_accordee DECIMAL(10,2),
    conditions_exploitation TEXT,
    redevance_annuelle DECIMAL(10,2),
    statut_concession ENUM('active', 'suspendue', 'expiree', 'resiliee') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (id_demande) REFERENCES demande_concession(id_demande),
    FOREIGN KEY (id_zone) REFERENCES zone_aquacole(id_zone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table de suivi de production
CREATE TABLE suivi_production (
    id_suivi INT AUTO_INCREMENT PRIMARY KEY,
    id_concession INT NOT NULL,
    annee INT NOT NULL,
    trimestre INT,
    production_realisee DECIMAL(10,2),
    chiffre_affaires DECIMAL(15,2),
    emplois_effectifs INT,
    date_declaration DATE NOT NULL,
    observations TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (id_concession) REFERENCES concession_accordee(id_concession) ON DELETE CASCADE,
    UNIQUE KEY unique_suivi (id_concession, annee, trimestre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table de liaison demande-zone (relation N:M)
CREATE TABLE demande_zone (
    id_demande INT NOT NULL,
    id_zone INT NOT NULL,
    superficie_demandee DECIMAL(10,2),
    priorite INT DEFAULT 1,
    date_demande_zone TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_demande, id_zone),
    FOREIGN KEY (id_demande) REFERENCES demande_concession(id_demande) ON DELETE CASCADE,
    FOREIGN KEY (id_zone) REFERENCES zone_aquacole(id_zone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================================
-- INDEX POUR PERFORMANCE
-- =====================================================================================

-- Index sur les clés étrangères
CREATE INDEX idx_demande_demandeur ON demande_concession(id_demandeur);
CREATE INDEX idx_localisation_demande ON localisation_projet(id_demande);
CREATE INDEX idx_projet_demande ON projet_aquaculture(id_demande);
CREATE INDEX idx_projet_type ON projet_aquaculture(id_type_aquaculture);
CREATE INDEX idx_document_demande ON document(id_demande);
CREATE INDEX idx_evaluation_demande ON evaluation(id_demande);
CREATE INDEX idx_evaluation_evaluateur ON evaluation(id_evaluateur);
CREATE INDEX idx_concession_demande ON concession_accordee(id_demande);
CREATE INDEX idx_concession_zone ON concession_accordee(id_zone);
CREATE INDEX idx_suivi_concession ON suivi_production(id_concession);
CREATE INDEX idx_representant_morale ON representant_legal(id_personne_morale);

-- Index sur les statuts et dates
CREATE INDEX idx_demande_statut ON demande_concession(statut_demande);
CREATE INDEX idx_demande_date ON demande_concession(date_demande);
CREATE INDEX idx_zone_statut ON zone_aquacole(statut_zone);
CREATE INDEX idx_zone_type ON zone_aquacole(type_zone);
CREATE INDEX idx_concession_statut ON concession_accordee(statut_concession);

-- Index composites pour requêtes fréquentes
CREATE INDEX idx_demande_statut_date ON demande_concession(statut_demande, date_demande);
CREATE INDEX idx_localisation_geo ON localisation_projet(wilaya, commune);
CREATE INDEX idx_zone_disponible ON zone_aquacole(statut_zone, superficie_disponible);

-- Index sur les emails pour authentification
CREATE INDEX idx_personne_physique_email ON personne_physique(email);
CREATE INDEX idx_personne_morale_email ON personne_morale(email_siege);
CREATE INDEX idx_utilisateur_email ON utilisateur(email);

-- =====================================================================================
-- TRIGGERS MYSQL (Simplifiés pour compatibilité)
-- =====================================================================================

DELIMITER $$

-- Trigger pour générer automatiquement le numéro de demande
CREATE TRIGGER trigger_generate_numero_demande 
BEFORE INSERT ON demande_concession
FOR EACH ROW
BEGIN
    DECLARE year_part VARCHAR(4);
    DECLARE sequence_part VARCHAR(6);
    DECLARE counter INT;
    
    IF NEW.numero_demande IS NULL OR NEW.numero_demande = '' THEN
        SET year_part = YEAR(CURDATE());
        
        SELECT COUNT(*) + 1 INTO counter
        FROM demande_concession 
        WHERE YEAR(date_demande) = YEAR(CURDATE());
        
        SET sequence_part = LPAD(counter, 6, '0');
        SET NEW.numero_demande = CONCAT('AQ-', year_part, '-', sequence_part);
    END IF;
    
    -- Définir la date de demande si elle n'est pas fournie
    IF NEW.date_demande IS NULL THEN
        SET NEW.date_demande = CURDATE();
    END IF;
END$$

-- Trigger pour générer automatiquement le numéro de concession
CREATE TRIGGER trigger_generate_numero_concession 
BEFORE INSERT ON concession_accordee
FOR EACH ROW
BEGIN
    DECLARE year_part VARCHAR(4);
    DECLARE sequence_part VARCHAR(4);
    DECLARE counter INT;
    
    IF NEW.numero_concession IS NULL OR NEW.numero_concession = '' THEN
        SET year_part = YEAR(CURDATE());
        
        SELECT COUNT(*) + 1 INTO counter
        FROM concession_accordee 
        WHERE YEAR(date_attribution) = YEAR(CURDATE());
        
        SET sequence_part = LPAD(counter, 4, '0');
        SET NEW.numero_concession = CONCAT('CONC-', year_part, '-', sequence_part);
    END IF;
    
    -- Définir la date d'attribution si elle n'est pas fournie
    IF NEW.date_attribution IS NULL THEN
        SET NEW.date_attribution = CURDATE();
    END IF;
END$$

-- Trigger pour définir la date de déclaration par défaut
CREATE TRIGGER trigger_suivi_production_date
BEFORE INSERT ON suivi_production
FOR EACH ROW
BEGIN
    IF NEW.date_declaration IS NULL THEN
        SET NEW.date_declaration = CURDATE();
    END IF;
END$$

DELIMITER ;

-- =====================================================================================
-- VUES MÉTIER (Simplifiées)
-- =====================================================================================

-- Vue des demandes en cours avec informations du demandeur
CREATE VIEW v_demandes_en_cours AS
SELECT 
    d.id_demande,
    d.numero_demande,
    d.denomination_projet,
    CASE 
        WHEN dem.type_demandeur = 'physique' THEN CONCAT(pp.prenom, ' ', pp.nom)
        ELSE pm.raison_sociale
    END as nom_demandeur,
    CASE 
        WHEN dem.type_demandeur = 'physique' THEN pp.email
        ELSE pm.email_siege
    END as email_demandeur,
    d.date_demande,
    d.statut_demande,
    l.wilaya,
    l.commune,
    l.superficie_terre,
    l.superficie_mer
FROM demande_concession d
JOIN demandeur dem ON d.id_demandeur = dem.id_demandeur
LEFT JOIN personne_physique pp ON dem.id_demandeur = pp.id_demandeur
LEFT JOIN personne_morale pm ON dem.id_demandeur = pm.id_demandeur
LEFT JOIN localisation_projet l ON d.id_demande = l.id_demande
WHERE d.statut_demande IN ('soumise', 'en_cours');

-- Vue des zones disponibles
CREATE VIEW v_zones_disponibles AS
SELECT 
    id_zone,
    nom_zone,
    type_zone,
    wilaya,
    commune,
    superficie_totale,
    superficie_disponible,
    (superficie_totale - IFNULL(superficie_disponible, 0)) as superficie_occupee,
    ROUND((IFNULL(superficie_disponible, 0) / superficie_totale * 100), 2) as pourcentage_disponible,
    description,
    conditions_particulieres
FROM zone_aquacole 
WHERE statut_zone IN ('disponible', 'partiellement_occupee')
AND IFNULL(superficie_disponible, 0) > 0;

-- =====================================================================================
-- DONNÉES DE RÉFÉRENCE
-- =====================================================================================

-- Types d'aquaculture de base
INSERT INTO type_aquaculture (nom_type, description, milieu_elevage) VALUES 
('Pisciculture marine', 'Élevage de poissons en milieu marin (dorade, loup, etc.)', 'eau_mer'),
('Pisciculture continentale', 'Élevage de poissons en eau douce (carpe, truite, etc.)', 'eau_douce'),
('Conchyliculture', 'Élevage de mollusques (huîtres, moules, palourdes)', 'eau_mer'),
('Carcinoculture', 'Élevage de crustacés (crevettes, crabes, écrevisses)', 'eau_saumatre'),
('Algoculture', 'Culture d\'algues marines et d\'eau douce', 'eau_mer'),
('Aquaculture intégrée', 'Système polyculture associant plusieurs espèces', 'eau_douce');

-- Utilisateur administrateur par défaut (mot de passe: admin123)
INSERT INTO utilisateur (nom_utilisateur, email, mot_de_passe_hash, nom, prenom, role, departement) 
VALUES ('admin', 'admin@aquaculture.dz', SHA2('admin123', 256), 'Administrateur', 'Système', 'admin', 'Direction Générale');

-- Quelques zones aquacoles d'exemple
INSERT INTO zone_aquacole (nom_zone, type_zone, wilaya, commune, superficie_totale, superficie_disponible, description) VALUES
('Zone Marine Alger Est', 'marine', 'Alger', 'Bordj El Kiffan', 500.00, 350.00, 'Zone côtière idéale pour l\'élevage de poissons marins'),
('Zone Marine Oran Ouest', 'marine', 'Oran', 'Ain El Turck', 750.00, 600.00, 'Zone marine avec excellentes conditions pour l\'aquaculture'),
('Barrage Beni Haroun', 'freshwater', 'Mila', 'Beni Haroun', 200.00, 150.00, 'Zone d\'eau douce pour la pisciculture continentale'),
('Lac Tonga', 'freshwater', 'El Tarf', 'El Kala', 300.00, 250.00, 'Lac naturel adapté à l\'aquaculture'),
('Sebkha d\'Oran', 'brackish', 'Oran', 'Oran', 400.00, 300.00, 'Zone d\'eau saumâtre pour espèces adaptées');

-- =====================================================================================
-- FIN DU SCRIPT
-- =====================================================================================

COMMIT;

-- Affichage du résumé
SELECT 'Base de données SYSTÈME DE GESTION DES CONCESSIONS AQUACOLES créée avec succès!' as message;
SELECT COUNT(*) as nb_tables FROM information_schema.tables WHERE table_schema = DATABASE() AND table_type = 'BASE TABLE';
SELECT COUNT(*) as nb_vues FROM information_schema.views WHERE table_schema = DATABASE();

-- Vérification des données de référence
SELECT 'Types d\'aquaculture créés:' as info;
SELECT id_type, nom_type, milieu_elevage FROM type_aquaculture;

SELECT 'Zones aquacoles créées:' as info;
SELECT id_zone, nom_zone, type_zone, wilaya FROM zone_aquacole;

SELECT 'Utilisateur admin créé avec succès (login: admin, password: admin123)' as info;
