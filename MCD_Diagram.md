# Diagramme MCD - Système Aquaculture

## Représentation Visuelle des Entités et Relations

```
                                    SYSTÈME DE GESTION DES CONCESSIONS AQUACOLES
                                                    ALGÉRIE

┌─────────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                           ENTITÉS PRINCIPALES                                                │
└─────────────────────────────────────────────────────────────────────────────────────────────────────────────┘

                                    ┌─────────────────────────┐
                                    │      DEMANDEUR          │
                                    │ ─────────────────────── │
                                    │ + id_demandeur (PK)     │
                                    │ + type_demandeur        │
                                    │ + date_creation         │
                                    │ + statut_actif          │
                                    └─────────────┬───────────┘
                                                  │
                        ┌─────────────────────────┼─────────────────────────┐
                        │                         │                         │
                        ▼                         ▼                         ▼
            ┌─────────────────────────┐  ┌─────────────────────────┐  ┌─────────────────────────┐
            │   PERSONNE_PHYSIQUE     │  │   PERSONNE_MORALE       │  │  REPRESENTANT_LEGAL     │
            │ ─────────────────────── │  │ ─────────────────────── │  │ ─────────────────────── │
            │ + civilite              │  │ + raison_sociale        │  │ + id_representant (PK)  │
            │ + nom                   │  │ + forme_juridique       │  │ + id_personne_morale(FK)│
            │ + prenom                │  │ + registre_commerce     │  │ + civilite              │
            │ + date_naissance        │  │ + nif                   │  │ + nom                   │
            │ + lieu_naissance        │  │ + adresse_siege         │  │ + prenom                │
            │ + adresse               │  │ + code_postal_siege     │  │ + fonction              │
            │ + telephone             │  │ + ville_siege           │  │ + email                 │
            │ + email                 │  │ + telephone_siege       │  │ + telephone             │
            │ + num_identite          │  │ + email_siege           │  └─────────────────────────┘
            └─────────────────────────┘  │ + capital_social        │
                                         └─────────────────────────┘

                                    ┌─────────────────────────┐
                                    │  DEMANDE_CONCESSION     │
                                    │ ─────────────────────── │
                                    │ + id_demande (PK)       │
                                    │ + id_demandeur (FK)     │
                                    │ + numero_demande        │
                                    │ + denomination_projet   │
                                    │ + date_demande          │
                                    │ + statut_demande        │
                                    │ + date_soumission       │
                                    │ + commentaires_admin    │
                                    └─────────────┬───────────┘
                                                  │
                        ┌─────────────────────────┼─────────────────────────┐
                        │                         │                         │
                        ▼                         ▼                         ▼
            ┌─────────────────────────┐  ┌─────────────────────────┐  ┌─────────────────────────┐
            │  LOCALISATION_PROJET    │  │   PROJET_AQUACULTURE    │  │       DOCUMENT          │
            │ ─────────────────────── │  │ ─────────────────────── │  │ ─────────────────────── │
            │ + id_localisation (PK)  │  │ + id_projet (PK)        │  │ + id_document (PK)      │
            │ + id_demande (FK)       │  │ + id_demande (FK)       │  │ + id_demande (FK)       │
            │ + wilaya                │  │ + id_type_aqua (FK)     │  │ + type_document         │
            │ + daira                 │  │ + description_technique │  │ + nom_fichier           │
            │ + commune               │  │ + capacite_production   │  │ + chemin_fichier        │
            │ + lieu_dit              │  │ + investissement_prevu  │  │ + taille_fichier        │
            │ + superficie_terre      │  │ + emplois_crees         │  │ + date_upload           │
            │ + superficie_mer        │  │ + duree_concession      │  │ + obligatoire           │
            │ + coordonnee_a,b,c,d    │  │ + date_debut_prevue     │  │ + valide                │
            └─────────────────────────┘  └─────────────────────────┘  └─────────────────────────┘

                                    ┌─────────────────────────┐
                                    │   TYPE_AQUACULTURE      │
                                    │ ─────────────────────── │
                                    │ + id_type (PK)          │
                                    │ + nom_type              │
                                    │ + description           │
                                    │ + milieu_elevage        │
                                    │ + actif                 │
                                    └─────────────────────────┘

            ┌─────────────────────────┐                      ┌─────────────────────────┐
            │     ZONE_AQUACOLE       │                      │      EVALUATION         │
            │ ─────────────────────── │                      │ ─────────────────────── │
            │ + id_zone (PK)          │                      │ + id_evaluation (PK)    │
            │ + nom_zone              │                      │ + id_demande (FK)       │
            │ + type_zone             │                      │ + id_evaluateur (FK)    │
            │ + wilaya                │                      │ + date_evaluation       │
            │ + commune               │                      │ + score_technique       │
            │ + superficie_totale     │                      │ + score_economique      │
            │ + superficie_disponible │                      │ + score_environnemental │
            │ + coordonnees_centre    │                      │ + score_total           │
            │ + statut_zone           │                      │ + recommandation        │
            │ + description           │                      │ + commentaires          │
            └─────────────────────────┘                      └─────────────────────────┘

                                    ┌─────────────────────────┐
                                    │      UTILISATEUR        │
                                    │ ─────────────────────── │
                                    │ + id_utilisateur (PK)   │
                                    │ + nom_utilisateur       │
                                    │ + email                 │
                                    │ + mot_de_passe_hash     │
                                    │ + nom                   │
                                    │ + prenom                │
                                    │ + role                  │
                                    │ + departement           │
                                    │ + telephone             │
                                    │ + date_creation         │
                                    │ + derniere_connexion    │
                                    │ + actif                 │
                                    └─────────────────────────┘

            ┌─────────────────────────┐                      ┌─────────────────────────┐
            │  CONCESSION_ACCORDEE    │                      │   SUIVI_PRODUCTION      │
            │ ─────────────────────── │                      │ ─────────────────────── │
            │ + id_concession (PK)    │                      │ + id_suivi (PK)         │
            │ + id_demande (FK)       │                      │ + id_concession (FK)    │
            │ + id_zone (FK)          │                      │ + annee                 │
            │ + numero_concession     │                      │ + trimestre             │
            │ + date_attribution      │                      │ + production_realisee   │
            │ + date_debut            │                      │ + chiffre_affaires      │
            │ + date_fin              │                      │ + emplois_effectifs     │
            │ + superficie_accordee   │                      │ + date_declaration      │
            │ + conditions_exploitation│                      │ + observations          │
            │ + redevance_annuelle    │                      └─────────────────────────┘
            │ + statut_concession     │
            └─────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                        RELATIONS PRINCIPALES                                                 │
└─────────────────────────────────────────────────────────────────────────────────────────────────────────────┘

DEMANDEUR (1) ──────────── (N) DEMANDE_CONCESSION
    │
    ├── PERSONNE_PHYSIQUE (héritage)
    └── PERSONNE_MORALE (héritage)
            │
            └── (1) ──────────── (N) REPRESENTANT_LEGAL

DEMANDE_CONCESSION (1) ──────────── (1) LOCALISATION_PROJET
DEMANDE_CONCESSION (1) ──────────── (N) PROJET_AQUACULTURE
DEMANDE_CONCESSION (1) ──────────── (N) DOCUMENT
DEMANDE_CONCESSION (1) ──────────── (N) EVALUATION
DEMANDE_CONCESSION (1) ──────────── (1) CONCESSION_ACCORDEE

TYPE_AQUACULTURE (1) ──────────── (N) PROJET_AQUACULTURE

UTILISATEUR (1) ──────────── (N) EVALUATION

ZONE_AQUACOLE (1) ──────────── (N) CONCESSION_ACCORDEE

CONCESSION_ACCORDEE (1) ──────────── (N) SUIVI_PRODUCTION

┌─────────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                      RELATION MANY-TO-MANY                                                  │
└─────────────────────────────────────────────────────────────────────────────────────────────────────────────┘

DEMANDE_CONCESSION (N) ←──── DEMANDE_ZONE ────→ (N) ZONE_AQUACOLE
                            ┌─────────────────────────┐
                            │     DEMANDE_ZONE        │
                            │ ─────────────────────── │
                            │ + id_demande (FK)       │
                            │ + id_zone (FK)          │
                            │ + superficie_demandee   │
                            │ + priorite              │
                            │ + date_demande_zone     │
                            └─────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                        WORKFLOW DES STATUTS                                                 │
└─────────────────────────────────────────────────────────────────────────────────────────────────────────────┘

DEMANDE_CONCESSION.statut_demande:
┌───────────┐    ┌──────────┐    ┌──────────┐    ┌─────────────┐
│ brouillon │───▶│ soumise  │───▶│ en_cours │───▶│ approuvee   │
└───────────┘    └──────────┘    └──────────┘    └─────────────┘
                                       │               │
                                       ▼               ▼
                                 ┌──────────┐    ┌─────────────────┐
                                 │ rejetee  │    │ CONCESSION_     │
                                 └──────────┘    │ ACCORDEE        │
                                       ▲         └─────────────────┘
                                       │
                                 ┌──────────┐
                                 │suspendue │
                                 └──────────┘

CONCESSION_ACCORDEE.statut_concession:
┌────────┐    ┌───────────┐    ┌─────────┐    ┌──────────┐
│ active │───▶│ suspendue │───▶│ expiree │    │ resiliee │
└────────┘    └───────────┘    └─────────┘    └──────────┘

┌─────────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│                                      CONTRAINTES MÉTIER                                                     │
└─────────────────────────────────────────────────────────────────────────────────────────────────────────────┘

1. UNICITÉ:
   - numero_demande (UNIQUE)
   - email (UNIQUE par type de demandeur)
   - num_identite (UNIQUE)
   - registre_commerce (UNIQUE)
   - numero_concession (UNIQUE)

2. CONTRAINTES TEMPORELLES:
   - date_fin > date_debut (CONCESSION_ACCORDEE)
   - date_debut_prevue < date_fin_prevue (PROJET_AQUACULTURE)

3. CONTRAINTES NUMÉRIQUES:
   - superficie_* >= 0
   - score_* BETWEEN 0 AND 20
   - capital_social >= 0
   - investissement_prevu >= 0

4. CONTRAINTES RÉFÉRENTIELLES:
   - CASCADE DELETE pour documents liés à une demande
   - RESTRICT DELETE pour demandeur ayant des demandes actives
   - SET NULL pour évaluateur supprimé

5. RÈGLES MÉTIER:
   - Une zone 'occupee' ne peut pas avoir superficie_disponible > 0
   - Une demande 'approuvee' doit avoir au moins une évaluation positive
   - Une concession ne peut être créée que pour une demande 'approuvee'
```

## Légende des Symboles

- `(PK)` : Clé Primaire
- `(FK)` : Clé Étrangère  
- `(1)` : Cardinalité Un
- `(N)` : Cardinalité Plusieurs
- `───▶` : Relation orientée
- `←────→` : Relation bidirectionnelle
- `│` : Héritage/Spécialisation

## Types de Données Recommandés

### Énumérations (ENUM)
```sql
-- Statuts et types principaux
type_demandeur: ('physique', 'morale')
statut_demande: ('brouillon', 'soumise', 'en_cours', 'approuvee', 'rejetee', 'suspendue')
statut_zone: ('disponible', 'partiellement_occupee', 'occupee', 'reservee')
type_zone: ('marine', 'freshwater', 'brackish')
milieu_elevage: ('eau_mer', 'eau_douce', 'eau_saumatre')
role: ('admin', 'evaluateur', 'gestionnaire')
recommandation: ('approuver', 'rejeter', 'demander_complements')
```

### Contraintes de Format
```sql
-- Expressions régulières pour validation
email: '^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
telephone_algerie: '^\+213[0-9]{9}$'
coordonnees: '^-?[0-9]{1,3}\.[0-9]{1,6},-?[0-9]{1,3}\.[0-9]{1,6}$'
```
