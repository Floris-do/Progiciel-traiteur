-- =====================================================
-- Progiciel Traiteur - Base de données (MySQL / MariaDB)
-- ATTENTION : ce script supprime et recrée la base.
-- =====================================================

DROP DATABASE IF EXISTS progiciel_traiteur;
CREATE DATABASE progiciel_traiteur
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE progiciel_traiteur;
SET NAMES utf8mb4;

-- Compte du traiteur (un seul compte possible)
CREATE TABLE utilisateur (
    id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
    identifiant  VARCHAR(100) NOT NULL,
    mail         VARCHAR(150) NOT NULL,
    mdp          VARCHAR(255) NOT NULL COMMENT 'Hash password_hash(), jamais en clair',
    compte_unique TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT 'Toujours 1 : interdit un second compte',
    PRIMARY KEY (id),
    UNIQUE KEY uq_utilisateur_identifiant (identifiant),
    UNIQUE KEY uq_utilisateur_mail (mail),
    UNIQUE KEY uq_utilisateur_unique (compte_unique),
    CONSTRAINT chk_utilisateur_unique CHECK (compte_unique = 1)
) ENGINE=InnoDB;

-- Clients (informations affichées sur les commandes)
CREATE TABLE client (
    id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nom         VARCHAR(100) NOT NULL,
    prenom      VARCHAR(100) NOT NULL,
    societe     VARCHAR(150) NULL,
    adresse     VARCHAR(255) NOT NULL,
    code_postal CHAR(5)      NOT NULL,
    ville       VARCHAR(100) NOT NULL,
    tel         VARCHAR(20)  NOT NULL,
    mail        VARCHAR(150) NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB;

-- Carte
CREATE TABLE categorie (
    id  INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nom VARCHAR(100) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_categorie_nom (nom)
) ENGINE=InnoDB;

INSERT INTO categorie (nom) VALUES ('Plats préparés'), ('Boissons'), ('Pizzas');

CREATE TABLE plat (
    id             INT UNSIGNED NOT NULL AUTO_INCREMENT,
    categorie_id   INT UNSIGNED NOT NULL,
    nom            VARCHAR(150) NOT NULL,
    description    TEXT NULL,
    prix           DECIMAL(8,2) NOT NULL CHECK (prix > 0),
    photo          VARCHAR(255) NULL COMMENT 'Chemin du fichier image',
    allergenes     VARCHAR(255) NULL,
    disponible     TINYINT(1)   NOT NULL DEFAULT 1 COMMENT '1 = visible, 0 = masqué',
    retire         TINYINT(1)   NOT NULL DEFAULT 0 COMMENT 'Supprimé de la carte, conservé pour l''historique',
    quantite_stock INT UNSIGNED NOT NULL DEFAULT 0,
    seuil_alerte   INT UNSIGNED NOT NULL DEFAULT 3 COMMENT 'Alerte si quantite_stock <= seuil',
    PRIMARY KEY (id),
    CONSTRAINT fk_plat_categorie FOREIGN KEY (categorie_id) REFERENCES categorie(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Commandes (insérées directement en base, déjà payées)
CREATE TABLE commande (
    id            INT UNSIGNED NOT NULL AUTO_INCREMENT,
    client_id     INT UNSIGNED NOT NULL,
    date_commande DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    statut        ENUM('a_valider', 'a_preparer', 'a_livrer', 'en_livraison', 'livree', 'annulee') NOT NULL DEFAULT 'a_valider'
                  COMMENT 'En livraison seulement si un livreur est attribué ; livree = retirée du tableau',
    date_prete    DATETIME NULL COMMENT 'Remplie au passage à a_livrer',
    total         DECIMAL(10,2) NOT NULL DEFAULT 0 COMMENT 'Total des articles HT' CHECK (total >= 0),
    notes_client  TEXT NULL,
    PRIMARY KEY (id),
    KEY idx_commande_statut (statut),
    KEY idx_commande_date (date_commande),
    CONSTRAINT fk_commande_client FOREIGN KEY (client_id) REFERENCES client(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE ligne_commande (
    commande_id   INT UNSIGNED NOT NULL,
    plat_id       INT UNSIGNED NOT NULL,
    quantite      SMALLINT UNSIGNED NOT NULL CHECK (quantite > 0),
    prix_unitaire DECIMAL(8,2) NOT NULL COMMENT 'Prix HT figé au moment de la commande',
    mis           TINYINT(1) NOT NULL DEFAULT 0 COMMENT 'Case cochée : quantité déduite du stock',
    PRIMARY KEY (commande_id, plat_id),
    CONSTRAINT fk_ligne_commande FOREIGN KEY (commande_id) REFERENCES commande(id) ON DELETE CASCADE,
    CONSTRAINT fk_ligne_plat     FOREIGN KEY (plat_id)     REFERENCES plat(id)     ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Livreurs (en livraison s'ils ont une commande en_livraison, sinon en attente)
CREATE TABLE livreur (
    id              INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nom             VARCHAR(100) NOT NULL,
    prenom          VARCHAR(100) NOT NULL,
    date_naissance  DATE NULL COMMENT 'Sert à calculer l''âge',
    photo           VARCHAR(255) NULL,
    zone            VARCHAR(100) NULL,
    tel             VARCHAR(20)  NOT NULL,
    moyen_transport VARCHAR(50)  NOT NULL,
    latitude        DECIMAL(9,6) NULL COMMENT 'Position actuelle',
    longitude       DECIMAL(9,6) NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB;

-- Livraisons (le statut est celui de la commande)
CREATE TABLE livraison (
    id             INT UNSIGNED NOT NULL AUTO_INCREMENT,
    commande_id    INT UNSIGNED NOT NULL,
    livreur_id     INT UNSIGNED NULL COMMENT 'NULL tant qu''aucun livreur n''est attribué ; peut l''être dès a_preparer',
    adresse        VARCHAR(255) NOT NULL,
    code_postal    CHAR(5)      NOT NULL,
    ville          VARCHAR(100) NOT NULL,
    latitude       DECIMAL(9,6) NULL COMMENT 'Destination',
    longitude      DECIMAL(9,6) NULL,
    date_livraison DATE NOT NULL,
    heure_prevue   TIME NOT NULL COMMENT 'Heure demandée',
    heure_arrivee  TIME NULL COMMENT 'Arrivée estimée du livreur',
    duree_trajet   SMALLINT UNSIGNED NULL COMMENT 'En minutes',
    PRIMARY KEY (id),
    UNIQUE KEY uq_livraison_commande (commande_id),
    CONSTRAINT fk_livraison_commande FOREIGN KEY (commande_id) REFERENCES commande(id) ON DELETE CASCADE,
    CONSTRAINT fk_livraison_livreur  FOREIGN KEY (livreur_id)  REFERENCES livreur(id)  ON DELETE SET NULL
) ENGINE=InnoDB;