# MCD - Modèle Conceptuel de Données
## Système de Gestion des Concessions Aquacoles - Algérie

### Vue d'ensemble du système
Ce MCD représente la structure conceptuelle d'un système de gestion des demandes de concessions aquacoles en Algérie, supportant les processus de demande, d'évaluation et de gestion des zones aquacoles.

---

## 🏗️ ENTITÉS PRINCIPALES

### 1. **DEMANDEUR** (Porteur de projet)
**Attributs:**
- `id_demandeur` (PK) : Identifiant unique
- `type_demandeur` : ENUM('physique', 'morale')
- `date_creation` : Date de création du profil
- `statut_actif` : BOOLEAN

**Spécialisations:**

#### 1.1 **PERSONNE_PHYSIQUE** (hérite de DEMANDEUR)
- `civilite` : ENUM('M.', 'Mme', 'Mlle')
- `nom` : VARCHAR(100) NOT NULL
- `prenom` : VARCHAR(100) NOT NULL
- `date_naissance` : DATE NOT NULL
- `lieu_naissance` : VARCHAR(100) NOT NULL
- `adresse` : TEXT NOT NULL
- `code_postal` : VARCHAR(10)
- `ville` : VARCHAR(100) NOT NULL
- `pays` : VARCHAR(50) DEFAULT 'Algérie'
- `telephone` : VARCHAR(20) NOT NULL
- `email` : VARCHAR(100) NOT NULL UNIQUE
- `num_identite` : VARCHAR(50) NOT NULL UNIQUE

#### 1.2 **PERSONNE_MORALE** (hérite de DEMANDEUR)
- `raison_sociale` : VARCHAR(200) NOT NULL
- `forme_juridique` : ENUM('SARL', 'EURL', 'SA', 'SNC', 'SCS', 'SCA', 'GIE', 'Coopérative', 'Autre')
- `registre_commerce` : VARCHAR(50) NOT NULL UNIQUE
- `nif` : VARCHAR(50) NOT NULL UNIQUE
- `adresse_siege` : TEXT NOT NULL
- `code_postal_siege` : VARCHAR(10)
- `ville_siege` : VARCHAR(100) NOT NULL
- `pays_siege` : VARCHAR(50) DEFAULT 'Algérie'
- `telephone_siege` : VARCHAR(20) NOT NULL
- `email_siege` : VARCHAR(100) NOT NULL
- `capital_social` : DECIMAL(15,2)

### 2. **REPRESENTANT_LEGAL** (pour personnes morales)
**Attributs:**
- `id_representant` (PK) : Identifiant unique
- `id_personne_morale` (FK) : Référence vers PERSONNE_MORALE
- `civilite` : ENUM('M.', 'Mme')
- `nom` : VARCHAR(100) NOT NULL
- `prenom` : VARCHAR(100) NOT NULL
- `fonction` : VARCHAR(100) NOT NULL
- `email` : VARCHAR(100) NOT NULL
- `telephone` : VARCHAR(20) NOT NULL

### 3. **DEMANDE_CONCESSION**
**Attributs:**
- `id_demande` (PK) : Identifiant unique
- `id_demandeur` (FK) : Référence vers DEMANDEUR
- `numero_demande` : VARCHAR(50) UNIQUE (généré automatiquement)
- `denomination_projet` : VARCHAR(200) NOT NULL
- `date_demande` : DATE NOT NULL
- `statut_demande` : ENUM('brouillon', 'soumise', 'en_cours', 'approuvee', 'rejetee', 'suspendue')
- `date_soumission` : DATETIME
- `date_derniere_modification` : DATETIME
- `commentaires_admin` : TEXT
- `motif_rejet` : TEXT

### 4. **LOCALISATION_PROJET**
**Attributs:**
- `id_localisation` (PK) : Identifiant unique
- `id_demande` (FK) : Référence vers DEMANDE_CONCESSION
- `wilaya` : VARCHAR(100) NOT NULL
- `daira` : VARCHAR(100) NOT NULL
- `commune` : VARCHAR(100) NOT NULL
- `lieu_dit` : VARCHAR(200)
- `superficie_terre` : DECIMAL(10,2) (en m²)
- `superficie_mer` : DECIMAL(10,2) (en hectares)
- `coordonnee_a` : VARCHAR(50) (latitude, longitude)
- `coordonnee_b` : VARCHAR(50)
- `coordonnee_c` : VARCHAR(50)
- `coordonnee_d` : VARCHAR(50)

### 5. **TYPE_AQUACULTURE**
**Attributs:**
- `id_type` (PK) : Identifiant unique
- `nom_type` : VARCHAR(100) NOT NULL
- `description` : TEXT
- `milieu_elevage` : ENUM('eau_mer', 'eau_douce', 'eau_saumatre')
- `actif` : BOOLEAN DEFAULT TRUE

**Exemples de types:**
- Pisciculture (élevage de poissons)
- Conchyliculture (élevage de mollusques)
- Carcinoculture (élevage de crustacés)

### 6. **PROJET_AQUACULTURE**
**Attributs:**
- `id_projet` (PK) : Identifiant unique
- `id_demande` (FK) : Référence vers DEMANDE_CONCESSION
- `id_type_aquaculture` (FK) : Référence vers TYPE_AQUACULTURE
- `description_technique` : TEXT
- `capacite_production` : DECIMAL(10,2)
- `unite_production` : VARCHAR(50) (tonnes/an, kg/an, etc.)
- `investissement_prevu` : DECIMAL(15,2)
- `emplois_crees` : INTEGER
- `duree_concession_demandee` : INTEGER (en années)
- `date_debut_prevue` : DATE
- `date_fin_prevue` : DATE

### 7. **ZONE_AQUACOLE**
**Attributs:**
- `id_zone` (PK) : Identifiant unique
- `nom_zone` : VARCHAR(200) NOT NULL
- `type_zone` : ENUM('marine', 'freshwater', 'brackish')
- `wilaya` : VARCHAR(100) NOT NULL
- `commune` : VARCHAR(100) NOT NULL
- `superficie_totale` : DECIMAL(10,2)
- `superficie_disponible` : DECIMAL(10,2)
- `coordonnees_centre` : VARCHAR(50)
- `statut_zone` : ENUM('disponible', 'partiellement_occupee', 'occupee', 'reservee')
- `description` : TEXT
- `conditions_particulieres` : TEXT

### 8. **DOCUMENT**
**Attributs:**
- `id_document` (PK) : Identifiant unique
- `id_demande` (FK) : Référence vers DEMANDE_CONCESSION
- `type_document` : ENUM('identite', 'registre_commerce', 'etude_technique', 'plan_financement', 'autre')
- `nom_fichier` : VARCHAR(255) NOT NULL
- `chemin_fichier` : VARCHAR(500) NOT NULL
- `taille_fichier` : BIGINT
- `type_mime` : VARCHAR(100)
- `date_upload` : DATETIME NOT NULL
- `obligatoire` : BOOLEAN DEFAULT FALSE
- `valide` : BOOLEAN DEFAULT NULL
- `commentaire_validation` : TEXT

### 9. **EVALUATION**
**Attributs:**
- `id_evaluation` (PK) : Identifiant unique
- `id_demande` (FK) : Référence vers DEMANDE_CONCESSION
- `id_evaluateur` (FK) : Référence vers UTILISATEUR
- `date_evaluation` : DATETIME NOT NULL
- `score_technique` : DECIMAL(3,2) (sur 20)
- `score_economique` : DECIMAL(3,2) (sur 20)
- `score_environnemental` : DECIMAL(3,2) (sur 20)
- `score_total` : DECIMAL(3,2) (sur 20)
- `recommandation` : ENUM('approuver', 'rejeter', 'demander_complements')
- `commentaires` : TEXT
- `conditions_particulieres` : TEXT

### 10. **UTILISATEUR** (Administrateurs et évaluateurs)
**Attributs:**
- `id_utilisateur` (PK) : Identifiant unique
- `nom_utilisateur` : VARCHAR(100) NOT NULL UNIQUE
- `email` : VARCHAR(100) NOT NULL UNIQUE
- `mot_de_passe_hash` : VARCHAR(255) NOT NULL
- `nom` : VARCHAR(100) NOT NULL
- `prenom` : VARCHAR(100) NOT NULL
- `role` : ENUM('admin', 'evaluateur', 'gestionnaire')
- `departement` : VARCHAR(100)
- `telephone` : VARCHAR(20)
- `date_creation` : DATETIME NOT NULL
- `derniere_connexion` : DATETIME
- `actif` : BOOLEAN DEFAULT TRUE

### 11. **CONCESSION_ACCORDEE**
**Attributs:**
- `id_concession` (PK) : Identifiant unique
- `id_demande` (FK) : Référence vers DEMANDE_CONCESSION
- `id_zone` (FK) : Référence vers ZONE_AQUACOLE
- `numero_concession` : VARCHAR(50) UNIQUE
- `date_attribution` : DATE NOT NULL
- `date_debut` : DATE NOT NULL
- `date_fin` : DATE NOT NULL
- `superficie_accordee` : DECIMAL(10,2)
- `conditions_exploitation` : TEXT
- `redevance_annuelle` : DECIMAL(10,2)
- `statut_concession` : ENUM('active', 'suspendue', 'expiree', 'resiliee')

### 12. **SUIVI_PRODUCTION**
**Attributs:**
- `id_suivi` (PK) : Identifiant unique
- `id_concession` (FK) : Référence vers CONCESSION_ACCORDEE
- `annee` : INTEGER NOT NULL
- `trimestre` : INTEGER (1-4)
- `production_realisee` : DECIMAL(10,2)
- `chiffre_affaires` : DECIMAL(15,2)
- `emplois_effectifs` : INTEGER
- `date_declaration` : DATE NOT NULL
- `observations` : TEXT

---

## 🔗 RELATIONS PRINCIPALES

### Relations 1:N (Un vers Plusieurs)
1. **DEMANDEUR** → **DEMANDE_CONCESSION** (1:N)
   - Un demandeur peut faire plusieurs demandes

2. **PERSONNE_MORALE** → **REPRESENTANT_LEGAL** (1:N)
   - Une personne morale peut avoir plusieurs représentants

3. **DEMANDE_CONCESSION** → **LOCALISATION_PROJET** (1:1)
   - Une demande a une localisation unique

4. **DEMANDE_CONCESSION** → **PROJET_AQUACULTURE** (1:N)
   - Une demande peut concerner plusieurs types d'aquaculture

5. **DEMANDE_CONCESSION** → **DOCUMENT** (1:N)
   - Une demande peut avoir plusieurs documents

6. **DEMANDE_CONCESSION** → **EVALUATION** (1:N)
   - Une demande peut avoir plusieurs évaluations

7. **UTILISATEUR** → **EVALUATION** (1:N)
   - Un utilisateur peut évaluer plusieurs demandes

8. **ZONE_AQUACOLE** → **CONCESSION_ACCORDEE** (1:N)
   - Une zone peut avoir plusieurs concessions

9. **DEMANDE_CONCESSION** → **CONCESSION_ACCORDEE** (1:1)
   - Une demande approuvée devient une concession

10. **CONCESSION_ACCORDEE** → **SUIVI_PRODUCTION** (1:N)
    - Une concession a plusieurs suivis de production

### Relations N:M (Plusieurs vers Plusieurs)
1. **DEMANDE_CONCESSION** ↔ **ZONE_AQUACOLE**
   - Une demande peut concerner plusieurs zones
   - Une zone peut être demandée par plusieurs demandes
   - **Table de liaison:** `DEMANDE_ZONE`

2. **PROJET_AQUACULTURE** ↔ **TYPE_AQUACULTURE**
   - Un projet peut combiner plusieurs types d'aquaculture
   - **Relation déjà gérée par la FK dans PROJET_AQUACULTURE**

---

## 📋 CONTRAINTES ET RÈGLES MÉTIER

### Contraintes d'Intégrité
1. **Unicité:**
   - Numéro de demande unique
   - Email unique par demandeur
   - Numéro d'identité unique (personnes physiques)
   - Registre de commerce unique (personnes morales)

2. **Contraintes de domaine:**
   - Dates cohérentes (date_fin > date_debut)
   - Superficies positives
   - Scores d'évaluation entre 0 et 20
   - Coordonnées géographiques valides

3. **Contraintes référentielles:**
   - Toute demande doit avoir un demandeur valide
   - Toute évaluation doit référencer une demande existante
   - Toute concession doit référencer une demande approuvée

### Règles Métier
1. **Gestion des statuts:**
   - Une demande ne peut être évaluée que si elle est "soumise"
   - Une concession ne peut être créée que pour une demande "approuvée"
   - Une zone "occupée" ne peut pas accepter de nouvelles demandes

2. **Validation des données:**
   - Format email valide
   - Numéros de téléphone algériens (+213)
   - Coordonnées géographiques dans les limites de l'Algérie

3. **Workflow des demandes:**
   - brouillon → soumise → en_cours → (approuvee|rejetee)
   - Possibilité de suspension à tout moment

---

## 🎯 INDEX RECOMMANDÉS

### Index Primaires (automatiques)
- Tous les champs `id_*` (clés primaires)

### Index Secondaires Recommandés
```sql
-- Performance des recherches
CREATE INDEX idx_demande_statut ON DEMANDE_CONCESSION(statut_demande);
CREATE INDEX idx_demande_date ON DEMANDE_CONCESSION(date_demande);
CREATE INDEX idx_demandeur_email ON PERSONNE_PHYSIQUE(email);
CREATE INDEX idx_demandeur_email_morale ON PERSONNE_MORALE(email_siege);
CREATE INDEX idx_zone_statut ON ZONE_AQUACOLE(statut_zone);
CREATE INDEX idx_zone_type ON ZONE_AQUACOLE(type_zone);
CREATE INDEX idx_localisation_wilaya ON LOCALISATION_PROJET(wilaya);
CREATE INDEX idx_document_type ON DOCUMENT(type_document);
CREATE INDEX idx_evaluation_score ON EVALUATION(score_total);
CREATE INDEX idx_concession_statut ON CONCESSION_ACCORDEE(statut_concession);
```

---

## 📊 VUES MÉTIER SUGGÉRÉES

### Vue des demandes en cours
```sql
CREATE VIEW v_demandes_en_cours AS
SELECT 
    d.numero_demande,
    d.denomination_projet,
    CASE 
        WHEN dem.type_demandeur = 'physique' THEN CONCAT(pp.prenom, ' ', pp.nom)
        ELSE pm.raison_sociale
    END as demandeur,
    d.date_demande,
    d.statut_demande,
    l.wilaya,
    l.commune
FROM DEMANDE_CONCESSION d
JOIN DEMANDEUR dem ON d.id_demandeur = dem.id_demandeur
LEFT JOIN PERSONNE_PHYSIQUE pp ON dem.id_demandeur = pp.id_demandeur
LEFT JOIN PERSONNE_MORALE pm ON dem.id_demandeur = pm.id_demandeur
JOIN LOCALISATION_PROJET l ON d.id_demande = l.id_demande
WHERE d.statut_demande IN ('soumise', 'en_cours');
```

### Vue des zones disponibles
```sql
CREATE VIEW v_zones_disponibles AS
SELECT 
    nom_zone,
    type_zone,
    wilaya,
    commune,
    superficie_disponible,
    description
FROM ZONE_AQUACOLE 
WHERE statut_zone IN ('disponible', 'partiellement_occupee')
AND superficie_disponible > 0;
```

---

## 🔄 ÉVOLUTIONS FUTURES POSSIBLES

1. **Géolocalisation avancée:**
   - Intégration avec des systèmes GIS
   - Stockage de polygones géographiques

2. **Workflow avancé:**
   - Système de notifications
   - Historique des modifications
   - Délégation de tâches

3. **Reporting et analytics:**
   - Tableaux de bord
   - Statistiques de production
   - Analyses prédictives

4. **Intégrations externes:**
   - Systèmes de paiement
   - Services météorologiques
   - Bases de données environnementales

---

*Ce MCD constitue la base conceptuelle pour le développement du système de gestion des concessions aquacoles. Il peut être adapté selon les besoins spécifiques et les évolutions réglementaires.*
