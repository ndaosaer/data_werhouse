-- ============================================================
--  BASE DE DONNÉES SOURCE - E-COMMERCE OLTP
--  Projet L3 Data Warehouse 2026
-- ============================================================

CREATE DATABASE IF NOT EXISTS ecommerce_source
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE ecommerce_source;

-- --------------------------------------------------------
-- TABLE: categories
-- --------------------------------------------------------
CREATE TABLE categories (
    id_categorie  INT AUTO_INCREMENT PRIMARY KEY,
    nom_categorie VARCHAR(100) NOT NULL,
    description   TEXT,
    created_at    DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- --------------------------------------------------------
-- TABLE: produits
-- --------------------------------------------------------
CREATE TABLE produits (
    id_produit       INT AUTO_INCREMENT PRIMARY KEY,
    id_categorie     INT NOT NULL,
    nom_produit      VARCHAR(200) NOT NULL,
    description      TEXT,
    marque           VARCHAR(100),
    prix_unitaire    DECIMAL(10,2) NOT NULL,
    cout_achat       DECIMAL(10,2),
    stock_disponible INT DEFAULT 0,
    poids_kg         DECIMAL(6,3),
    created_at       DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_categorie) REFERENCES categories(id_categorie)
);

-- --------------------------------------------------------
-- TABLE: clients
-- --------------------------------------------------------
CREATE TABLE clients (
    id_client        INT AUTO_INCREMENT PRIMARY KEY,
    nom              VARCHAR(100) NOT NULL,
    prenom           VARCHAR(100) NOT NULL,
    email            VARCHAR(150) UNIQUE NOT NULL,
    telephone        VARCHAR(20),
    genre            ENUM('M','F','Autre') DEFAULT 'Autre',
    date_naissance   DATE,
    date_inscription DATETIME DEFAULT CURRENT_TIMESTAMP,
    ville            VARCHAR(100),
    region           VARCHAR(100),
    pays             VARCHAR(100) DEFAULT 'Sénégal',
    code_postal      VARCHAR(20),
    segment          ENUM('Bronze','Argent','Or','Platinum') DEFAULT 'Bronze'
);

-- --------------------------------------------------------
-- TABLE: vendeurs
-- --------------------------------------------------------
CREATE TABLE vendeurs (
    id_vendeur        INT AUTO_INCREMENT PRIMARY KEY,
    nom_vendeur       VARCHAR(200) NOT NULL,
    email_vendeur     VARCHAR(150) UNIQUE NOT NULL,
    telephone_vendeur VARCHAR(20),
    categorie_vendeur VARCHAR(100),
    pays_vendeur      VARCHAR(100),
    note_moyenne      DECIMAL(3,2) DEFAULT 0.00,
    date_inscription  DATETIME DEFAULT CURRENT_TIMESTAMP,
    statut            ENUM('Actif','Inactif','Suspendu') DEFAULT 'Actif'
);

-- --------------------------------------------------------
-- TABLE: commandes
-- --------------------------------------------------------
CREATE TABLE commandes (
    id_commande    INT AUTO_INCREMENT PRIMARY KEY,
    id_client      INT NOT NULL,
    id_vendeur     INT NOT NULL,
    date_commande  DATETIME DEFAULT CURRENT_TIMESTAMP,
    statut         ENUM('En attente','Confirmée','Expédiée','Livrée','Annulée') DEFAULT 'En attente',
    mode_paiement  ENUM('Carte','Mobile Money','Virement','Cash') DEFAULT 'Carte',
    adresse_livraison VARCHAR(300),
    ville_livraison   VARCHAR(100),
    pays_livraison    VARCHAR(100),
    code_postal_livraison VARCHAR(20),
    frais_livraison   DECIMAL(8,2) DEFAULT 0.00,
    remise_globale    DECIMAL(5,2) DEFAULT 0.00,
    montant_total     DECIMAL(12,2),
    date_livraison    DATETIME,
    notes             TEXT,
    FOREIGN KEY (id_client)  REFERENCES clients(id_client),
    FOREIGN KEY (id_vendeur) REFERENCES vendeurs(id_vendeur)
);

-- --------------------------------------------------------
-- TABLE: lignes_commande
-- --------------------------------------------------------
CREATE TABLE lignes_commande (
    id_ligne      INT AUTO_INCREMENT PRIMARY KEY,
    id_commande   INT NOT NULL,
    id_produit    INT NOT NULL,
    quantite      INT NOT NULL DEFAULT 1,
    prix_unitaire DECIMAL(10,2) NOT NULL,
    remise_ligne  DECIMAL(5,2) DEFAULT 0.00,
    montant_ligne DECIMAL(12,2) GENERATED ALWAYS AS
                  (quantite * prix_unitaire * (1 - remise_ligne/100)) STORED,
    FOREIGN KEY (id_commande) REFERENCES commandes(id_commande),
    FOREIGN KEY (id_produit)  REFERENCES produits(id_produit)
);

-- --------------------------------------------------------
-- TABLE: paiements
-- --------------------------------------------------------
CREATE TABLE paiements (
    id_paiement   INT AUTO_INCREMENT PRIMARY KEY,
    id_commande   INT NOT NULL UNIQUE,
    montant       DECIMAL(12,2) NOT NULL,
    mode_paiement ENUM('Carte','Mobile Money','Virement','Cash'),
    statut        ENUM('En attente','Validé','Refusé','Remboursé') DEFAULT 'En attente',
    date_paiement DATETIME DEFAULT CURRENT_TIMESTAMP,
    reference     VARCHAR(100),
    FOREIGN KEY (id_commande) REFERENCES commandes(id_commande)
);

-- --------------------------------------------------------
-- TABLE: retours
-- --------------------------------------------------------
CREATE TABLE retours (
    id_retour   INT AUTO_INCREMENT PRIMARY KEY,
    id_ligne    INT NOT NULL,
    quantite_retournee INT DEFAULT 1,
    motif       VARCHAR(300),
    date_retour DATETIME DEFAULT CURRENT_TIMESTAMP,
    statut      ENUM('Demandé','Accepté','Refusé','Remboursé') DEFAULT 'Demandé',
    FOREIGN KEY (id_ligne) REFERENCES lignes_commande(id_ligne)
);

-- ============================================================
--  DONNÉES DE DÉMONSTRATION (30 lignes par table principale)
--  Pour +1000 lignes, utiliser generatedata.com avec ce schéma
-- ============================================================

-- Catégories
INSERT INTO categories (nom_categorie, description) VALUES
('Électronique',   'Smartphones, ordinateurs, accessoires tech'),
('Mode Homme',     'Vêtements et chaussures pour homme'),
('Mode Femme',     'Vêtements et chaussures pour femme'),
('Maison & Déco',  'Mobilier, décoration, électroménager'),
('Sport & Loisirs','Articles de sport et activités de plein air'),
('Beauté & Santé', 'Cosmétiques, soins et bien-être'),
('Alimentation',   'Produits alimentaires et boissons'),
('Jouets & Enfants','Jouets, jeux et accessoires bébé');

-- Vendeurs
INSERT INTO vendeurs (nom_vendeur, email_vendeur, telephone_vendeur, categorie_vendeur, pays_vendeur, note_moyenne) VALUES
('TechPro Dakar',       'contact@techprodakar.sn',  '+221771234567', 'Électronique',   'Sénégal', 4.5),
('FashionWave',         'info@fashionwave.com',      '+221776543210', 'Mode',           'Sénégal', 4.2),
('AfriShop',            'ventes@afrishop.com',       '+221781234567', 'Multi-catégorie','Sénégal', 4.7),
('GlobalTech Import',   'sales@globaltech.com',      '+12125551234',  'Électronique',   'USA',     4.0),
('MarocStyle',          'commande@marocstyle.ma',    '+212522001122', 'Mode',           'Maroc',   3.9),
('ChinaGoods',          'export@chinagoods.cn',      '+862012345678', 'Multi-catégorie','Chine',   3.7),
('SportZone Africa',    'order@sportzoneafrica.com', '+221791234567', 'Sport',          'Sénégal', 4.3),
('BeautyCorner',        'hello@beautycorner.sn',     '+221771112233', 'Beauté',         'Sénégal', 4.6);

-- Produits (exemples)
INSERT INTO produits (id_categorie, nom_produit, marque, prix_unitaire, cout_achat, stock_disponible, poids_kg) VALUES
(1, 'Smartphone Galaxy A54',    'Samsung',  289000, 195000, 45,  0.202),
(1, 'Laptop IdeaPad 3',         'Lenovo',   549000, 380000, 20,  1.700),
(1, 'Écouteurs Bluetooth TWS',  'Anker',     35000,  18000, 200, 0.050),
(1, 'Batterie externe 20000mAh','Xiaomi',    28000,  14000, 150, 0.440),
(2, 'Polo Classic',             'Zara',      18500,   8000, 80,  0.250),
(2, 'Jean Slim Fit',            'Levi\'s',   45000,  22000, 60,  0.600),
(3, 'Robe Wax Africain',        'Artisan',   22000,   9000, 40,  0.350),
(3, 'Hijab Premium',            'Modesty',   8500,   3500, 120, 0.100),
(4, 'Ventilateur de table',     'Midea',     32000,  16000, 35,  2.500),
(4, 'Coussin décoratif set x4', 'IKEA',      19500,   8000, 55,  1.200),
(5, 'Ballon de football',       'Adidas',    25000,  12000, 90,  0.430),
(5, 'Tapis de yoga',            'Decathlon', 15000,   6500, 70,  1.000),
(6, 'Crème visage hydratante',  'Nivea',      7500,   3000, 180, 0.200),
(6, 'Parfum Oud 50ml',          'Arabian',   35000,  15000, 60,  0.150),
(7, 'Café Touba 500g',          'Local',      5000,   2200, 300, 0.500),
(8, 'Lego Classic 500 pcs',     'LEGO',      55000,  32000, 25,  1.300);

-- Clients (exemples)
INSERT INTO clients (nom, prenom, email, telephone, genre, date_naissance, date_inscription, ville, region, pays, code_postal, segment) VALUES
('Diallo',    'Amadou',   'amadou.diallo@gmail.com',    '+221771111111', 'M', '1990-03-15', '2023-01-10 09:30:00', 'Dakar',      'Dakar',        'Sénégal', '10000', 'Or'),
('Ndiaye',    'Fatou',    'fatou.ndiaye@yahoo.fr',      '+221772222222', 'F', '1985-07-22', '2023-02-14 11:00:00', 'Thiès',      'Thiès',        'Sénégal', '21000', 'Argent'),
('Sarr',      'Moussa',   'moussa.sarr@hotmail.com',    '+221773333333', 'M', '1992-11-01', '2023-03-05 14:45:00', 'Saint-Louis','Saint-Louis',  'Sénégal', '30000', 'Bronze'),
('Traoré',    'Aissatou', 'aissatou.traore@gmail.com',  '+221774444444', 'F', '1988-05-30', '2023-04-20 08:15:00', 'Ziguinchor', 'Ziguinchor',   'Sénégal', '50000', 'Platinum'),
('Fall',      'Ibrahim',  'ibrahim.fall@gmail.com',     '+221775555555', 'M', '1995-09-18', '2023-05-12 16:30:00', 'Dakar',      'Dakar',        'Sénégal', '10200', 'Or'),
('Mbaye',     'Mariama',  'mariama.mbaye@gmail.com',    '+221776666666', 'F', '1993-02-14', '2023-06-08 10:00:00', 'Kaolack',    'Kaolack',      'Sénégal', '35000', 'Argent'),
('Cissé',     'Oumar',    'oumar.cisse@gmail.com',      '+221777777777', 'M', '1987-12-25', '2023-07-01 09:00:00', 'Dakar',      'Dakar',        'Sénégal', '10300', 'Bronze'),
('Ba',        'Rokhaya',  'rokhaya.ba@gmail.com',       '+221778888888', 'F', '1996-06-10', '2023-08-15 13:20:00', 'Dakar',      'Dakar',        'Sénégal', '10100', 'Or'),
('Diop',      'Cheikh',   'cheikh.diop@gmail.com',      '+221779999999', 'M', '1991-04-05', '2023-09-22 07:45:00', 'Mbour',      'Thiès',        'Sénégal', '22000', 'Argent'),
('Koné',      'Hawa',     'hawa.kone@gmail.com',        '+221770000000', 'F', '1994-08-20', '2023-10-30 15:00:00', 'Dakar',      'Dakar',        'Sénégal', '10500', 'Bronze');

-- Commandes (exemples)
INSERT INTO commandes (id_client, id_vendeur, date_commande, statut, mode_paiement, adresse_livraison, ville_livraison, pays_livraison, code_postal_livraison, frais_livraison, remise_globale, montant_total, date_livraison) VALUES
(1, 1, '2024-01-15 10:30:00', 'Livrée',    'Mobile Money', 'Rue 10 Médina',    'Dakar',  'Sénégal', '10000', 2000, 5.0,  296450,  '2024-01-18 14:00:00'),
(2, 2, '2024-01-20 14:00:00', 'Livrée',    'Carte',        'Avenue Pompidou',  'Thiès',  'Sénégal', '21000', 3000, 0.0,  66000,   '2024-01-24 11:00:00'),
(3, 3, '2024-02-05 09:15:00', 'Livrée',    'Cash',         'Quartier Nord',    'St-Louis','Sénégal', '30000', 2500, 10.0, 30600,   '2024-02-09 10:30:00'),
(4, 1, '2024-02-10 16:45:00', 'Livrée',    'Mobile Money', 'Boucotte',         'Ziguinchor','Sénégal','50000',4000, 0.0,  327000,  '2024-02-15 09:00:00'),
(5, 4, '2024-03-01 11:00:00', 'Livrée',    'Carte',        'Plateau Dakar',    'Dakar',  'Sénégal', '10200', 0,    15.0, 243650,  '2024-03-05 16:00:00'),
(6, 5, '2024-03-15 08:30:00', 'Expédiée',  'Virement',     'Médina Baye',      'Kaolack','Sénégal', '35000', 3000, 5.0,  42275,   NULL),
(7, 2, '2024-04-02 13:20:00', 'Livrée',    'Mobile Money', 'Guédiawaye',       'Dakar',  'Sénégal', '10300', 1500, 0.0,  54000,   '2024-04-06 12:00:00'),
(8, 3, '2024-04-20 10:00:00', 'Confirmée', 'Carte',        'Sacré-Cœur 3',     'Dakar',  'Sénégal', '10100', 2000, 0.0,  21500,   NULL),
(9, 7, '2024-05-08 14:30:00', 'Livrée',    'Cash',         'Mbour Centre',     'Mbour',  'Sénégal', '22000', 2500, 0.0,  42500,   '2024-05-12 10:00:00'),
(10,6, '2024-05-20 09:45:00', 'Livrée',    'Mobile Money', 'Point E Dakar',    'Dakar',  'Sénégal', '10500', 1500, 0.0,  63000,   '2024-05-24 15:00:00');

-- Lignes de commande
INSERT INTO lignes_commande (id_commande, id_produit, quantite, prix_unitaire, remise_ligne) VALUES
(1,  1, 1, 289000, 5.0),
(2,  6, 1,  45000, 0.0),
(2,  5, 1,  18500, 0.0),
(3,  11,1,  25000, 10.0),
(4,  2, 1, 549000, 0.0),
(5,  3, 2,  35000, 10.0),
(5,  4, 2,  28000, 10.0),
(6,  13,3,   7500, 0.0),
(6,  14,1,  35000, 5.0),
(7,  7, 2,  22000, 0.0),
(8,  10,1,  19500, 0.0),
(9,  12,1,  15000, 0.0),
(9,  11,1,  25000, 0.0),
(10, 16,1,  55000, 0.0);

-- Paiements
INSERT INTO paiements (id_commande, montant, mode_paiement, statut, date_paiement, reference) VALUES
(1,  296450, 'Mobile Money', 'Validé',    '2024-01-15 10:35:00', 'PAY-2024-001'),
(2,   66000, 'Carte',        'Validé',    '2024-01-20 14:05:00', 'PAY-2024-002'),
(3,   30600, 'Cash',         'Validé',    '2024-02-05 09:20:00', 'PAY-2024-003'),
(4,  327000, 'Mobile Money', 'Validé',    '2024-02-10 16:50:00', 'PAY-2024-004'),
(5,  243650, 'Carte',        'Validé',    '2024-03-01 11:05:00', 'PAY-2024-005'),
(6,   42275, 'Virement',     'En attente','2024-03-15 08:35:00', 'PAY-2024-006'),
(7,   54000, 'Mobile Money', 'Validé',    '2024-04-02 13:25:00', 'PAY-2024-007'),
(8,   21500, 'Carte',        'Validé',    '2024-04-20 10:05:00', 'PAY-2024-008'),
(9,   42500, 'Cash',         'Validé',    '2024-05-08 14:35:00', 'PAY-2024-009'),
(10,  63000, 'Mobile Money', 'Validé',    '2024-05-20 09:50:00', 'PAY-2024-010');

-- ============================================================
-- NOTE : Pour générer +1000 lignes sur generatedata.com
-- Importer ce schéma et configurer :
--  - clients      : 200 lignes
--  - produits     : 100 lignes
--  - vendeurs     : 20 lignes
--  - commandes    : 500 lignes
--  - lignes_commande : 1200 lignes (2-3 par commande en moyenne)
-- ============================================================
