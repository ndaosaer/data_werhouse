-- ============================================================
--  DATA WAREHOUSE - MODÈLE EN ÉTOILE
--  Projet L3 Data Warehouse 2026
-- ============================================================

CREATE DATABASE IF NOT EXISTS ecommerce_dw
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE ecommerce_dw;

-- ============================================================
--  TABLES DE DIMENSIONS
-- ============================================================

-- --------------------------------------------------------
-- DIM_TEMPS
-- --------------------------------------------------------
CREATE TABLE dim_temps (
    id_temps       INT PRIMARY KEY,       -- Format: YYYYMMDD
    date_complete  DATE        NOT NULL,
    jour           TINYINT     NOT NULL,  -- 1-31
    mois           TINYINT     NOT NULL,  -- 1-12
    nom_mois       VARCHAR(20) NOT NULL,
    trimestre      TINYINT     NOT NULL,  -- 1-4
    annee          SMALLINT    NOT NULL,
    semaine        TINYINT     NOT NULL,  -- 1-53
    jour_semaine   TINYINT     NOT NULL,  -- 1=Lundi...7=Dimanche
    nom_jour       VARCHAR(15) NOT NULL,
    est_weekend    BOOLEAN     NOT NULL DEFAULT FALSE,
    est_ferie      BOOLEAN     NOT NULL DEFAULT FALSE
);

-- --------------------------------------------------------
-- DIM_PRODUIT
-- --------------------------------------------------------
CREATE TABLE dim_produit (
    id_produit_sk    INT AUTO_INCREMENT PRIMARY KEY,  -- Clé de substitution
    id_produit_nk    INT         NOT NULL,            -- Clé naturelle (source)
    nom_produit      VARCHAR(200) NOT NULL,
    marque           VARCHAR(100),
    categorie        VARCHAR(100) NOT NULL,
    sous_categorie   VARCHAR(100),
    prix_unitaire    DECIMAL(10,2) NOT NULL,
    cout_achat       DECIMAL(10,2),
    marge_pct        DECIMAL(5,2) GENERATED ALWAYS AS
                     (ROUND((prix_unitaire - cout_achat) / prix_unitaire * 100, 2)) STORED,
    gamme_prix       VARCHAR(30),   -- 'Budget', 'Milieu', 'Premium'
    date_debut       DATE NOT NULL,
    date_fin         DATE,          -- NULL = enregistrement courant (SCD Type 2)
    est_actif        BOOLEAN DEFAULT TRUE
);

-- --------------------------------------------------------
-- DIM_CLIENT
-- --------------------------------------------------------
CREATE TABLE dim_client (
    id_client_sk     INT AUTO_INCREMENT PRIMARY KEY,
    id_client_nk     INT         NOT NULL,
    nom              VARCHAR(100) NOT NULL,
    prenom           VARCHAR(100) NOT NULL,
    email            VARCHAR(150),
    genre            VARCHAR(10),
    tranche_age      VARCHAR(20),   -- '18-25', '26-35', '36-45', '46-55', '55+'
    segment_client   VARCHAR(20),   -- 'Bronze','Argent','Or','Platinum'
    ville            VARCHAR(100),
    region           VARCHAR(100),
    pays             VARCHAR(100),
    date_inscription DATE,
    est_actif        BOOLEAN DEFAULT TRUE
);

-- --------------------------------------------------------
-- DIM_LOCALISATION
-- --------------------------------------------------------
CREATE TABLE dim_localisation (
    id_localisation_sk INT AUTO_INCREMENT PRIMARY KEY,
    id_localisation_nk INT,
    ville              VARCHAR(100) NOT NULL,
    region             VARCHAR(100),
    pays               VARCHAR(100) NOT NULL,
    code_postal        VARCHAR(20),
    continent          VARCHAR(50)
);

-- --------------------------------------------------------
-- DIM_VENDEUR
-- --------------------------------------------------------
CREATE TABLE dim_vendeur (
    id_vendeur_sk    INT AUTO_INCREMENT PRIMARY KEY,
    id_vendeur_nk    INT         NOT NULL,
    nom_vendeur      VARCHAR(200) NOT NULL,
    categorie_vendeur VARCHAR(100),
    pays_vendeur     VARCHAR(100),
    note_moyenne     DECIMAL(3,2),
    niveau_vendeur   VARCHAR(20),   -- 'Débutant','Confirmé','Expert','Top'
    est_actif        BOOLEAN DEFAULT TRUE
);

-- ============================================================
--  TABLE DE FAITS
-- ============================================================

-- --------------------------------------------------------
-- FACT_VENTES
-- --------------------------------------------------------
CREATE TABLE fact_ventes (
    id_vente         BIGINT AUTO_INCREMENT PRIMARY KEY,

    -- Clés étrangères vers les dimensions
    id_temps_sk      INT NOT NULL,
    id_produit_sk    INT NOT NULL,
    id_client_sk     INT NOT NULL,
    id_localisation_sk INT NOT NULL,
    id_vendeur_sk    INT NOT NULL,

    -- Clés naturelles (pour traçabilité)
    id_commande_nk   INT NOT NULL,
    id_ligne_nk      INT NOT NULL,

    -- Mesures additives
    quantite         INT           NOT NULL DEFAULT 1,
    prix_unitaire    DECIMAL(10,2) NOT NULL,
    remise_pct       DECIMAL(5,2)  DEFAULT 0.00,
    montant_brut     DECIMAL(12,2) NOT NULL,
    montant_remise   DECIMAL(12,2) DEFAULT 0.00,
    montant_net      DECIMAL(12,2) NOT NULL,
    cout_achat_total DECIMAL(12,2),
    marge_brute      DECIMAL(12,2),
    frais_livraison  DECIMAL(8,2)  DEFAULT 0.00,

    -- Mesures semi-additives
    -- (stock_restant: valable à un instant T, ne pas sommer)
    stock_restant    INT,

    -- Indicateurs
    est_retourne     BOOLEAN DEFAULT FALSE,

    -- Contraintes
    FOREIGN KEY (id_temps_sk)        REFERENCES dim_temps(id_temps),
    FOREIGN KEY (id_produit_sk)      REFERENCES dim_produit(id_produit_sk),
    FOREIGN KEY (id_client_sk)       REFERENCES dim_client(id_client_sk),
    FOREIGN KEY (id_localisation_sk) REFERENCES dim_localisation(id_localisation_sk),
    FOREIGN KEY (id_vendeur_sk)      REFERENCES dim_vendeur(id_vendeur_sk),

    -- Index pour les requêtes analytiques fréquentes
    INDEX idx_temps      (id_temps_sk),
    INDEX idx_produit    (id_produit_sk),
    INDEX idx_client     (id_client_sk),
    INDEX idx_commande   (id_commande_nk)
);

-- ============================================================
--  POPULATION DE DIM_TEMPS (2023-01-01 → 2025-12-31)
--  Script de génération automatique
-- ============================================================

DELIMITER //
CREATE PROCEDURE fill_dim_temps(p_start DATE, p_end DATE)
BEGIN
    DECLARE v_date DATE DEFAULT p_start;
    DECLARE v_dow  TINYINT;
    DECLARE v_nom_jour VARCHAR(15);
    DECLARE v_nom_mois VARCHAR(20);

    WHILE v_date <= p_end DO
        SET v_dow = DAYOFWEEK(v_date);  -- 1=Dim, 2=Lun, ..., 7=Sam

        SET v_nom_jour = ELT(
            WEEKDAY(v_date) + 1,
            'Lundi','Mardi','Mercredi','Jeudi','Vendredi','Samedi','Dimanche'
        );

        SET v_nom_mois = ELT(
            MONTH(v_date),
            'Janvier','Février','Mars','Avril','Mai','Juin',
            'Juillet','Août','Septembre','Octobre','Novembre','Décembre'
        );

        INSERT IGNORE INTO dim_temps VALUES (
            DATE_FORMAT(v_date, '%Y%m%d'),                -- id_temps
            v_date,                                        -- date_complete
            DAY(v_date),                                   -- jour
            MONTH(v_date),                                 -- mois
            v_nom_mois,                                    -- nom_mois
            QUARTER(v_date),                               -- trimestre
            YEAR(v_date),                                  -- annee
            WEEK(v_date, 3),                               -- semaine (ISO)
            WEEKDAY(v_date) + 1,                          -- jour_semaine (1=Lun)
            v_nom_jour,                                    -- nom_jour
            IF(WEEKDAY(v_date) IN (5,6), TRUE, FALSE),    -- est_weekend
            FALSE                                          -- est_ferie (à compléter)
        );

        SET v_date = DATE_ADD(v_date, INTERVAL 1 DAY);
    END WHILE;
END //
DELIMITER ;

CALL fill_dim_temps('2023-01-01', '2025-12-31');
DROP PROCEDURE fill_dim_temps;

-- ============================================================
--  POPULATION DES DIMENSIONS (exemples depuis source)
-- ============================================================

-- DIM_LOCALISATION
INSERT INTO dim_localisation (ville, region, pays, code_postal, continent) VALUES
('Dakar',       'Dakar',        'Sénégal',  '10000', 'Afrique'),
('Thiès',       'Thiès',        'Sénégal',  '21000', 'Afrique'),
('Saint-Louis', 'Saint-Louis',  'Sénégal',  '30000', 'Afrique'),
('Ziguinchor',  'Ziguinchor',   'Sénégal',  '50000', 'Afrique'),
('Kaolack',     'Kaolack',      'Sénégal',  '35000', 'Afrique'),
('Mbour',       'Thiès',        'Sénégal',  '22000', 'Afrique'),
('Touba',       'Diourbel',     'Sénégal',  '23000', 'Afrique'),
('Abidjan',     'Lagunes',      'Côte d\'Ivoire','00225','Afrique'),
('Paris',       'Île-de-France','France',   '75001', 'Europe'),
('Casablanca',  'Grand Casablanca','Maroc', '20000', 'Afrique');

-- DIM_VENDEUR
INSERT INTO dim_vendeur (id_vendeur_nk, nom_vendeur, categorie_vendeur, pays_vendeur, note_moyenne, niveau_vendeur) VALUES
(1, 'TechPro Dakar',     'Électronique',   'Sénégal', 4.5, 'Expert'),
(2, 'FashionWave',       'Mode',           'Sénégal', 4.2, 'Confirmé'),
(3, 'AfriShop',          'Multi',          'Sénégal', 4.7, 'Top'),
(4, 'GlobalTech Import', 'Électronique',   'USA',     4.0, 'Confirmé'),
(5, 'MarocStyle',        'Mode',           'Maroc',   3.9, 'Confirmé'),
(6, 'ChinaGoods',        'Multi',          'Chine',   3.7, 'Débutant'),
(7, 'SportZone Africa',  'Sport',          'Sénégal', 4.3, 'Expert'),
(8, 'BeautyCorner',      'Beauté',         'Sénégal', 4.6, 'Expert');

-- DIM_CLIENT (exemple)
INSERT INTO dim_client (id_client_nk, nom, prenom, email, genre, tranche_age, segment_client, ville, region, pays, date_inscription) VALUES
(1,  'Diallo',  'Amadou',   'amadou.diallo@gmail.com',   'M', '26-35', 'Or',       'Dakar',       'Dakar',       'Sénégal', '2023-01-10'),
(2,  'Ndiaye',  'Fatou',    'fatou.ndiaye@yahoo.fr',     'F', '36-45', 'Argent',   'Thiès',       'Thiès',       'Sénégal', '2023-02-14'),
(3,  'Sarr',    'Moussa',   'moussa.sarr@hotmail.com',   'M', '26-35', 'Bronze',   'Saint-Louis', 'Saint-Louis', 'Sénégal', '2023-03-05'),
(4,  'Traoré',  'Aissatou', 'aissatou.traore@gmail.com', 'F', '36-45', 'Platinum', 'Ziguinchor',  'Ziguinchor',  'Sénégal', '2023-04-20'),
(5,  'Fall',    'Ibrahim',  'ibrahim.fall@gmail.com',    'M', '18-25', 'Or',       'Dakar',       'Dakar',       'Sénégal', '2023-05-12'),
(6,  'Mbaye',   'Mariama',  'mariama.mbaye@gmail.com',   'F', '26-35', 'Argent',   'Kaolack',     'Kaolack',     'Sénégal', '2023-06-08'),
(7,  'Cissé',   'Oumar',    'oumar.cisse@gmail.com',     'M', '36-45', 'Bronze',   'Dakar',       'Dakar',       'Sénégal', '2023-07-01'),
(8,  'Ba',      'Rokhaya',  'rokhaya.ba@gmail.com',      'F', '18-25', 'Or',       'Dakar',       'Dakar',       'Sénégal', '2023-08-15'),
(9,  'Diop',    'Cheikh',   'cheikh.diop@gmail.com',     'M', '26-35', 'Argent',   'Mbour',       'Thiès',       'Sénégal', '2023-09-22'),
(10, 'Koné',    'Hawa',     'hawa.kone@gmail.com',       'F', '18-25', 'Bronze',   'Dakar',       'Dakar',       'Sénégal', '2023-10-30');

-- DIM_PRODUIT (exemple)
INSERT INTO dim_produit (id_produit_nk, nom_produit, marque, categorie, prix_unitaire, cout_achat, gamme_prix, date_debut) VALUES
(1,  'Smartphone Galaxy A54',    'Samsung',  'Électronique', 289000, 195000, 'Premium',  '2023-01-01'),
(2,  'Laptop IdeaPad 3',         'Lenovo',   'Électronique', 549000, 380000, 'Premium',  '2023-01-01'),
(3,  'Écouteurs Bluetooth TWS',  'Anker',    'Électronique',  35000,  18000, 'Budget',   '2023-01-01'),
(4,  'Batterie externe 20000mAh','Xiaomi',   'Électronique',  28000,  14000, 'Budget',   '2023-01-01'),
(5,  'Polo Classic',             'Zara',     'Mode Homme',    18500,   8000, 'Milieu',   '2023-01-01'),
(6,  'Jean Slim Fit',            'Levi\'s',  'Mode Homme',    45000,  22000, 'Premium',  '2023-01-01'),
(7,  'Robe Wax Africain',        'Artisan',  'Mode Femme',    22000,   9000, 'Milieu',   '2023-01-01'),
(8,  'Hijab Premium',            'Modesty',  'Mode Femme',     8500,   3500, 'Budget',   '2023-01-01'),
(9,  'Ventilateur de table',     'Midea',    'Maison & Déco', 32000,  16000, 'Milieu',   '2023-01-01'),
(10, 'Coussin décoratif set x4', 'IKEA',     'Maison & Déco', 19500,   8000, 'Budget',   '2023-01-01'),
(11, 'Ballon de football',       'Adidas',   'Sport',         25000,  12000, 'Milieu',   '2023-01-01'),
(12, 'Tapis de yoga',            'Decathlon','Sport',         15000,   6500, 'Budget',   '2023-01-01'),
(13, 'Crème visage hydratante',  'Nivea',    'Beauté & Santé', 7500,   3000, 'Budget',   '2023-01-01'),
(14, 'Parfum Oud 50ml',          'Arabian',  'Beauté & Santé',35000,  15000, 'Premium',  '2023-01-01'),
(15, 'Café Touba 500g',          'Local',    'Alimentation',   5000,   2200, 'Budget',   '2023-01-01'),
(16, 'Lego Classic 500 pcs',     'LEGO',     'Jouets',        55000,  32000, 'Premium',  '2023-01-01');

-- ============================================================
--  REQUÊTES ANALYTIQUES UTILES (pour Tableau / Power BI)
-- ============================================================

-- 1. Chiffre d'affaires mensuel par année
-- SELECT t.annee, t.mois, t.nom_mois,
--        SUM(f.montant_net) AS ca_mensuel,
--        SUM(f.marge_brute) AS marge_mensuelle,
--        COUNT(DISTINCT f.id_commande_nk) AS nb_commandes
-- FROM fact_ventes f
-- JOIN dim_temps t ON f.id_temps_sk = t.id_temps
-- GROUP BY t.annee, t.mois, t.nom_mois
-- ORDER BY t.annee, t.mois;

-- 2. Top 10 produits par CA
-- SELECT p.nom_produit, p.categorie,
--        SUM(f.montant_net) AS ca_total,
--        SUM(f.quantite) AS qte_vendue
-- FROM fact_ventes f
-- JOIN dim_produit p ON f.id_produit_sk = p.id_produit_sk
-- GROUP BY p.nom_produit, p.categorie
-- ORDER BY ca_total DESC LIMIT 10;

-- 3. Analyse par région
-- SELECT l.region, l.pays,
--        SUM(f.montant_net) AS ca_region,
--        COUNT(DISTINCT f.id_client_sk) AS nb_clients
-- FROM fact_ventes f
-- JOIN dim_localisation l ON f.id_localisation_sk = l.id_localisation_sk
-- GROUP BY l.region, l.pays
-- ORDER BY ca_region DESC;

-- 4. Performance par vendeur
-- SELECT v.nom_vendeur, v.niveau_vendeur,
--        SUM(f.montant_net) AS ca_vendeur,
--        AVG(f.remise_pct) AS remise_moy,
--        COUNT(*) AS nb_ventes
-- FROM fact_ventes f
-- JOIN dim_vendeur v ON f.id_vendeur_sk = v.id_vendeur_sk
-- GROUP BY v.nom_vendeur, v.niveau_vendeur
-- ORDER BY ca_vendeur DESC;

-- 5. Analyse RFM simplifié (Récence, Fréquence, Montant)
-- SELECT c.nom, c.prenom, c.segment_client,
--        MAX(t.date_complete)     AS derniere_achat,
--        COUNT(DISTINCT f.id_commande_nk) AS frequence,
--        SUM(f.montant_net)       AS montant_total
-- FROM fact_ventes f
-- JOIN dim_client c ON f.id_client_sk  = c.id_client_sk
-- JOIN dim_temps  t ON f.id_temps_sk   = t.id_temps
-- GROUP BY c.nom, c.prenom, c.segment_client
-- ORDER BY montant_total DESC;
