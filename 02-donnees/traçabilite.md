# Traçabilité — Atelier 7 : modèle relationnel

## Stratégie d'héritage retenue

La classe `Ticket` est abstraite : elle ne peut pas être instanciée seule. J'ai retenu la stratégie **une table par classe concrète** (table-per-concrete-class). Il n'y a donc pas de table `ticket` ; les tables `incident` et `demande` portent chacune les attributs communs de `Ticket` (numéro, description, impact, urgence, priorité, statut, date de création et origine), en plus de leurs attributs propres.

Cette stratégie est adaptée aux classes concrètes retenues et à l'énoncé de l'atelier (« une table par classe concrète »). Elle permet de conserver des clés étrangères SQL ordinaires pour les associations : une pièce jointe et une ligne d'historique pointent vers `incident` ou `demande` par une clé étrangère explicite. La contrepartie est la duplication des colonnes communes et la nécessité de deux références possibles pour les compositions polymorphes. Une contrainte `CHECK` garantit qu'une pièce jointe ou une ligne d'historique est rattachée à un seul type de ticket.

Les identifiants `id` sont des clés primaires techniques `BIGINT` générées par PostgreSQL. Les numéros métier de ticket restent séparés et uniques.

## Associations et intégrité

- Le demandeur, le technicien affecté, le créateur éventuel du ticket et le manager sont des références vers `utilisateur`.
- Chaque incident et chaque demande relèvent d'un `service_catalogue`.
- Une `validation` référence obligatoirement une `demande` et un `utilisateur` validateur. Le couple demande/validateur est unique ; un refus exige un motif.
- `piece_jointe` et `historique_statut` sont des compositions : leurs clés étrangères utilisent `ON DELETE CASCADE` depuis l'incident ou la demande.
- L'historique conserve un ancien statut nullable pour l'événement initial, un nouveau statut, la date et l'auteur éventuel.
- La limite de trois pièces jointes par ticket et les rôles autorisés (par exemple manager ou DSI pour une validation) sont des règles métier qui doivent être contrôlées dans l'application ou par des triggers.

## Fichiers livrés

- `modele-relationnel.dbml` : représentation du modèle relationnel.
- `schema.sql` : schéma PostgreSQL, types énumérés, clés primaires/étrangères, contraintes et index.
