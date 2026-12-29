# Local Bike – Projet Analytics Engineering

## Contexte et objectif

Local Bike vend des vélos dans trois magasins aux États-Unis (Santa Cruz, Baldwin, Rowlett). L’objectif est de modéliser ses données pour aider l’équipe des opérations à optimiser les ventes et à maximiser le revenu.

## Axes d’analyse

| Axe | Questions métier |
|---|---|
| Clients | Qui sont les meilleurs clients ? Lesquels relancer ? |
| Produits | Quels produits, marques et catégories génèrent le chiffre d’affaires ? |
| Stocks | Où le stock est-il immobilisé ? |
| Magasins | Comment les ventes évoluent-elles par mois, trimestre et année ? |
| Équipe | Quelle est la contribution de chaque vendeur à son magasin ? |

## Données sources

Neuf tables chargées dans BigQuery : `customers`, `orders`, `order_items`, `products`, `categories`, `brands`, `stocks`, `stores`, `staffs`.

## Architecture dbt

`sources` → `staging` → `intermediate` → `mart`

| Couche | Rôle |
|---|---|
| `staging` | Nettoyer, renommer et typer les tables sources |
| `intermediate` | Joindre les tables et calculer les agrégations réutilisées |
| `mart` | Exposer les tables prêtes pour Power BI |

Modèles `staging` : un par table source (préfixe `stg_localbike_dataset__`).

Modèles `intermediate` (préfixe `int_localbike_dataset__`) :

- `sales` : ventes des commandes terminées, par client, magasin et date.
- `customer` : indicateurs par client.
- `inventory` : stocks enrichis des produits, marques, catégories et magasins.
- `monthly_sales`, `quarterly_sales`, `yearly_sales` : performance des magasins par période.

## Modèles mart

Préfixe commun : `mrt_localbike_dataset__`

| Modèle | Grain (une ligne par…) | Contenu |
|---|---|---|
| `customer_performance` | client | CA, commandes, panier moyen, récence, classements |
| `customer_segmentation` | client | Scores et segments RFM |
| `product_performance` | produit vendu | Quantités, CA net, Top 10, Bottom 10, produits chers à faible rotation |
| `inventory_performance` | magasin et produit | Quantité et valeur du stock au prix catalogue |
| `store_performance` | magasin, type de période et période | CA, croissance, part des ventes, rang |
| `staff_performance` | employé | Commandes, CA, panier moyen, rang dans le magasin |

## Règles de gestion

- **CA net** : `quantity * list_price * (1 - discount)`.
- **Commandes retenues** : les indicateurs de ventes (clients, produits, magasins, vendeurs) ne portent que sur les commandes `completed`.
- **RFM** : quintiles de 1 à 5 sur la récence, la fréquence et le montant. Les clients à égalité sont départagés par `customer_id`.
- **Produit cher à faible rotation** : quartile supérieur de prix net moyen et quartile inférieur de quantité vendue.

## Tests et documentation

- Tests génériques sur la couche `staging` : `unique` et `not_null` sur les clés, `relationships` entre les tables, `accepted_values` sur le statut de commande.
- Tests singuliers (dossier `tests/`) : valeurs positives des lignes de commande, remises valides, prix et stocks non négatifs.
- Documentation des modèles et des colonnes en français et en anglais (`schema.yml`, `mart_documentation.md`).

## Lancer le projet

Prérequis : un projet BigQuery contenant les données sources et une connexion dbt configurée.

```bash
dbt deps
dbt build
dbt docs generate
```

## Tableau de bord

Les tableaux de bord seront réalisés avec **Power BI**, à partir des modèles mart.

<img width="2560" height="1440" alt="image" src="https://github.com/user-attachments/assets/bbaf32ea-b539-4f17-a2a2-06e8f9ce96b0" />

## Insights et recommandations

_À compléter à partir du tableau de bord : 3 à 5 constats chiffrés, chacun avec une action proposée._

## Limites

- La valeur du stock est estimée au prix catalogue, et non au coût d’achat.
- Les produits sans vente terminée n’apparaissent pas dans `product_performance`.
