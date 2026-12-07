# Traçabilité — Ateliers 7 et 8 : modèle relationnel et contraintes

## Stratégie d'héritage retenue

La classe `Ticket` est abstraite : elle ne peut pas être instanciée seule. J'ai retenu la stratégie **une table par classe concrète** (table-per-concrete-class). Il n'y a donc pas de table `ticket` ; les tables `incident` et `demande` portent chacune les attributs communs de `Ticket` (numéro, description, impact, urgence, priorité, statut, date de création et origine), en plus de leurs attributs propres.

Cette stratégie est adaptée aux classes concrètes retenues et à l'énoncé de l'atelier (« une table par classe concrète »). Elle permet de conserver des clés étrangères SQL ordinaires pour les associations : une pièce jointe et une ligne d'historique pointent vers `incident` ou `demande` par une clé étrangère explicite. La contrepartie est la duplication des colonnes communes et la nécessité de deux références possibles pour les compositions polymorphes. Une contrainte `CHECK` garantit qu'une pièce jointe ou une ligne d'historique est rattachée à un seul type de ticket.

Les identifiants `id` sont des clés primaires techniques `BIGINT` générées par PostgreSQL. Les numéros métier de ticket restent séparés et uniques.

## Contraintes nommées et règles couvertes — Atelier 8

| Règle / contrainte | Implémentation PostgreSQL | Résultat testé |
|---|---|---|
| L'identité d'un utilisateur doit avoir un nom | `utilisateur.nom NOT NULL` | Test 1 : insertion refusée, SQLSTATE `23502` (valeur NULL interdite). |
| L'adresse e-mail identifie un utilisateur de façon unique | `uq_utilisateur_email` (`UNIQUE`) | Test 2 : doublon refusé, SQLSTATE `23505`. |
| Un service catalogue a un libellé unique | `uq_service_catalogue_libelle` (`UNIQUE`) | Contrainte déclarée dans le schéma. |
| Un numéro est unique pour chaque type de ticket | `uq_incident_numero`, `uq_demande_numero` (`UNIQUE`) | Contraintes déclarées dans le schéma. |
| Une pièce jointe respecte la limite de taille RG-12 (5 Mo) | `ck_piece_jointe_taille` (`CHECK`, 1 à 5120 Ko) | Test 3 : 5121 Ko refusés, SQLSTATE `23514`. |
| Le format de pièce jointe est une image autorisée ou un PDF (RG-12) | `ck_piece_jointe_format` (`CHECK`) | Contrainte déclarée dans le schéma. |
| Une pièce jointe est rattachée à un seul ticket concret | `ck_piece_jointe_un_seul_ticket` (`CHECK`) | Test 4 : pièce jointe sans ticket refusée, SQLSTATE `23514`. |
| Un refus de validation doit avoir un motif (RG-07) | `ck_validation_motif_refus` (`CHECK`) | Test 5 : motif vide refusé, SQLSTATE `23514`. |
| Un incident référence un service catalogue existant | `fk_incident_service` (`FOREIGN KEY`) | Test 6 : référence inexistante refusée, SQLSTATE `23503`. |
| Les statuts, dates et origines sont initialisés automatiquement | Clauses `DEFAULT` sur les tables `incident` et `demande` | Tests de réussite : statut/origine affichés par les `NOTICE`. |
| Les pièces jointes, validations et historiques ont la durée de vie de leur parent | `ON DELETE CASCADE` sur leurs clés étrangères vers incident/demande | Le test final vérifie la suppression en cascade des pièces jointes et de l'historique. |
| Le manager ou technicien supprimé ne doit pas invalider les tickets | `ON DELETE SET NULL` sur les références facultatives vers utilisateur | Défini sur les clés étrangères concernées. |
| Un service et un demandeur référencés ne peuvent pas être supprimés tant que le ticket existe | `ON DELETE RESTRICT` | Défini sur les clés étrangères concernées. |

PostgreSQL n'autorise pas de nommer individuellement les clauses `NOT NULL` et `DEFAULT` au même titre que les contraintes `CHECK`, `UNIQUE` et `FOREIGN KEY` dans la définition utilisée ici. Les contraintes relationnelles sont explicitement nommées ; les `NOT NULL` et `DEFAULT` sont écrits directement auprès de leurs colonnes.

## Associations et règles métier complémentaires

- Le demandeur, le technicien affecté, le créateur éventuel du ticket et le manager sont des références vers `utilisateur`.
- Chaque incident et chaque demande relèvent d'un `service_catalogue`.
- Une `validation` référence obligatoirement une `demande` et un `utilisateur` validateur. Le couple demande/validateur est unique.
- `piece_jointe` et `historique_statut` sont des compositions : leurs clés étrangères utilisent `ON DELETE CASCADE` depuis l'incident ou la demande.
- L'historique conserve un ancien statut nullable pour l'événement initial, un nouveau statut, la date et l'auteur éventuel.
- La limite de trois pièces jointes par ticket et les rôles autorisés (par exemple manager ou DSI pour une validation) nécessitent un contrôle applicatif ou un trigger : une contrainte `CHECK` ne peut pas compter les lignes d'autres enregistrements.

## Exécution des tests

1. Dans une base PostgreSQL de test vide, exécuter `02-donnees/schema.sql`.
2. Exécuter `02-donnees/tests-contraintes.sql` avec `psql` ou un client PostgreSQL.
3. Vérifier les `NOTICE` : six cas négatifs attendent une erreur (NOT NULL, UNIQUE, deux CHECK pour ticket/pièce jointe, CHECK RG-07, clé étrangère), deux insertions valides réussissent, puis le test `ON DELETE CASCADE` confirme la suppression des éléments composés. Le script annule ses données par `ROLLBACK`.

Messages attendus pour les six refus (le script affiche en plus le texte réel de PostgreSQL) :

1. NOT NULL : `null value in column "nom" of relation "utilisateur" violates not-null constraint`.
2. UNIQUE : `duplicate key value violates unique constraint "uq_utilisateur_email"`.
3. CHECK taille : `new row for relation "piece_jointe" violates check constraint "ck_piece_jointe_taille"`.
4. CHECK rattachement : `new row for relation "piece_jointe" violates check constraint "ck_piece_jointe_un_seul_ticket"`.
5. CHECK motif : `new row for relation "validation" violates check constraint "ck_validation_motif_refus"`.
6. FOREIGN KEY service : `insert or update on table "incident" violates foreign key constraint "fk_incident_service"`.

Les textes exacts de PostgreSQL sont récupérés à l'exécution par la fonction de test ; ils peuvent varier légèrement selon la version ou la langue du serveur. L'atelier n'ayant pas été exécuté sur une instance PostgreSQL dans cette session, ces messages sont les formes attendues, pas des sorties d'exécution vérifiées ici.

## Fichiers livrés

- `modele-relationnel.dbml` : représentation du modèle relationnel.
- `schema.sql` : schéma PostgreSQL, types énumérés, clés primaires/étrangères, contraintes nommées, valeurs par défaut et index.
- `tests-contraintes.sql` : six insertions devant échouer, deux insertions valides et vérification de la suppression en cascade.
- `traçabilite.md` : justification de l'héritage et correspondance des règles avec les contraintes et tests.
