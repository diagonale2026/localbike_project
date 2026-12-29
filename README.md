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
  
## Lineage

<img width="854" height="365" alt="Screenshot 2026-12-29 200601" src="https://github.com/user-attachments/assets/d7c3f3d9-4e90-4bba-b658-0e796878abf3" />

## Lancer le projet

Prérequis : un projet BigQuery contenant les données sources et une connexion dbt configurée.

```bash
dbt deps
dbt build
dbt docs generate
```

## Tableau de bord

Les tableaux de bord seront réalisés avec **Power BI**, à partir des modèles mart.

<img width="1161" height="657" alt="image" src="https://github.com/user-attachments/assets/29ed9ec2-34f3-4ce3-bcd6-6b0561c512e2" />


## Insights et recommandations

## Insights et recommandations

- **Baldwin réalise environ 70 % du CA** (commandes terminées). *Action : identifier ce qui le distingue (volume, panier, gamme) et l’appliquer aux deux autres magasins.*
- **La hausse du CA vient surtout du panier moyen** : environ 3 600 à 4 300 par trimestre en 2016, contre 4 800 à 5 200 en 2017, pour un nombre de commandes à peu près stable. *Action : proposer des accessoires et des montées en gamme, et chercher à augmenter le nombre de commandes.*
- **Au T1 2018, les trois magasins progressent** par rapport au T4 2017 : Baldwin +5 %, Santa Cruz +30 %, Rowlett +74 %. *Action : vérifier les produits et les commandes à l’origine de cette hausse avant d’ajuster les stocks.*
- **Rowlett est le plus petit magasin et ses ventes varient fortement** d’un trimestre à l’autre (de -45 % à +98 %). *Action : le suivre chaque mois et examiner sa clientèle et son stock.*
## Limites

- La valeur du stock est estimée au prix catalogue, et non au coût d’achat.
- Les produits sans vente terminée n’apparaissent pas dans `product_performance`.
