# 📦 Projets Data Warehouse — ENSAE Dakar | L3 Analyste Statisticien | 2025-2026

> Dépôt contenant deux projets de Systèmes d'Information Décisionnels réalisés dans le cadre du module **Systèmes d'Information Décisionnels** en Licence 3.

---

## 👥 Groupe

| Nom complet |
|---|
| Kouami Emmanuel Dossekou |
| Aïssatou Gueye |
| Gilbert Oumsaore |
| Saer Ndao |
| Mouhamadou Moustapha Sarr |

**Encadrante :** Mme Sokhna Faye Bessane

---

## 📁 Structure du dépôt

```
/
├── projet_ecommerce/
│   ├── rapport/
│   │   └── Rapport_SID_ShopSmart.pdf
│   ├── sql/
│   │   ├── 01_base_source_ecommerce.sql
│   │   └── 02_data_warehouse_etoile.sql
│   ├── dashboard/
│   │   └── app.py                        # Application Dash (Plotly)
│   └── README_ecommerce.md
│
├── tp_gendarmerie/
│   ├── rapport/
│   │   └── Rapport_SID_Gendarmerie.pdf
│   ├── modeles/
│   │   ├── schema_etoile.looping
│   │   ├── schema_constellation.looping
│   │   └── mcd_gendarmerie.looping
│   └── README_gendarmerie.md
│
├── .gitignore
└── README.md                             ← vous êtes ici
```

---

---

# 🛒 Projet 1 — SID pour une Entreprise d'E-Commerce (ShopSmart)

**Date de rendu :** 10 Avril 2026 | **Type :** Projet noté par groupe de 4 ou 5

### Objectif

Mettre en place un système d'information décisionnel complet pour **ShopSmart**, une entreprise fictive d'e-commerce spécialisée dans la vente en ligne de produits électroniques, de mode et d'équipements ménagers au Sénégal.

### Ce qui a été réalisé

**A. Analyse décisionnelle**
- Identification de 14 problèmes opérationnels et stratégiques du domaine e-commerce
- Proposition de 12 solutions via le SID (scoring fournisseurs, segmentation RFM, tableau de bord logistique, etc.)
- Définition des faits (Ventes, Livraisons, Satisfaction, Campagnes Marketing), mesures, dimensions et hiérarchies

**B. Modélisation multidimensionnelle**
- 4 schémas en étoile : `FACT_VENTES`, `FACT_LIVRAISONS`, `FACT_SATISFACTION`, `FACT_CAMPAGNES`
- 1 modèle en constellation global
- MCD de la base opérationnelle ShopSmart

**C. Intégration ETL avec Talend Data Integration**
- Connexion entre `shopsmart_operationnel` (base source) et `shopsmart_dw` (entrepôt)
- 7 jobs ETL : chargement de toutes les dimensions + tables de faits
- 1 Job Maître d'orchestration

**D. Restitution avec Dash (Plotly)**
- Application web multi-pages : Vue globale, Produits, Clients, Livraisons, Marketing
- KPIs : CA total 17,0M FCFA | Marge brute 6,5M FCFA | 199 commandes | Panier moyen 62k FCFA
- Connexion directe à `shopsmart_dw` via `mysql-connector-python`

### Stack technique

| Outil | Usage |
|---|---|
| MySQL / XAMPP / phpMyAdmin | Base source + Data Warehouse |
| Talend Open Studio (DI) | ETL (Extract, Transform, Load) |
| Python / Dash / Plotly | Tableaux de bord interactifs |
| pandas / mysql-connector-python | Manipulation et connexion données |

### Lancer le dashboard

```bash
# Installer les dépendances
pip install dash plotly pandas mysql-connector-python dash-bootstrap-components

# Démarrer XAMPP (Apache + MySQL)
# Importer les bases dans phpMyAdmin :
#   1. projet_ecommerce/sql/01_base_source_ecommerce.sql
#   2. projet_ecommerce/sql/02_data_warehouse_etoile.sql

# Lancer l'application
cd projet_ecommerce/dashboard
python app.py
# Ouvrir http://localhost:8050
```

### Dimensions du Data Warehouse

| Dimension | Description |
|---|---|
| `dim_temps` | Jour → Semaine → Mois → Trimestre → Année |
| `dim_produit` | Produit → Sous-catégorie → Catégorie |
| `dim_client` | Client → Segment → Groupe démographique |
| `dim_geographie` | Quartier → Ville → Région → Pays |
| `dim_transporteur` | Transporteur → Zone → Région |
| `dim_canal_vente` | Canal → Type de canal |
| `dim_canal_marketing` | Annonce → Campagne → Canal |

---

---

# 🏛️ TP — SID pour la Gendarmerie Nationale de la Foire

**Date de rendu :** 10 Avril 2026 | **Type :** TP noté par groupe de 4 ou 5

### Objectif

Mettre en place un système d'information décisionnel pour la **Gendarmerie Nationale de la Foire** (Dakar, Sénégal), permettant d'analyser les données opérationnelles : incidents, patrouilles, interventions et gardes à vue.

### Ce qui a été réalisé

**A. Analyse décisionnelle**
- Identification des problèmes de pilotage et de suivi opérationnel
- Proposition de solutions via le SID
- Définition des faits, mesures, dimensions et hiérarchies

**B. Modélisation multidimensionnelle**
- Schémas en étoile et/ou flocon selon les faits identifiés
- Modèle en constellation global
- MCD (Modèle Entité-Relation) réalisé avec **Looping**

### Faits principaux identifiés

| Table de faits | Description |
|---|---|
| `FACT_INCIDENTS` | Crimes, délits et infractions enregistrés |
| `FACT_PATROUILLES` | Sorties et rondes effectuées par les unités |
| `FACT_INTERVENTIONS` | Réponses aux appels et urgences |
| `FACT_GARDES_VUE` | Personnes placées en garde à vue |

### Dimensions principales

| Dimension | Hiérarchie |
|---|---|
| `DIM_TEMPS` | Jour → Semaine → Mois → Trimestre → Année |
| `DIM_LIEU` | Zone → Quartier → Arrondissement → Commune |
| `DIM_TYPE_INCIDENT` | Type → Catégorie → Gravité |
| `DIM_UNITE` | Agent → Brigade → Section → Escadron |
| `DIM_STATUT` | En cours → Résolu → Classé → Transmis |

### Stack technique

| Outil | Usage |
|---|---|
| **Looping** | Conception MCD et schémas multidimensionnels |
| **MySQL / XAMPP** | Base de données |
| **phpMyAdmin** | Administration |

---

---

## 🚀 Initialisation Git

```bash
git clone https://github.com/votre-compte/projets-sid-ensae.git
cd projets-sid-ensae
```

Pour pousser vos modifications :

```bash
git add .
git commit -m "Description de vos modifications"
git push origin main
```

---

## 📚 Références communes

- Ralph Kimball & Margy Ross, *The Data Warehouse Toolkit*, Wiley, 2013
- Bill Inmon, *Building the Data Warehouse*, Wiley, 2005
- Documentation Talend Open Studio : https://help.talend.com
- Documentation Plotly Dash : https://dash.plotly.com
- Documentation MySQL 8.0 : https://dev.mysql.com/doc/
- Documentation Looping : https://www.looping-mcd.fr
