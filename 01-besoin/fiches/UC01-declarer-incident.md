\# UC01 - Déclarer un incident



\- Acteur principal : Collaborateur

\- Acteurs secondaires : Annuaire Active Directory

\- Déclencheur : Un collaborateur constate que quelque chose ne fonctionne plus et veut le signaler à la DSI.

\- Préconditions : Le collaborateur dispose d'un compte dans l'annuaire de l'entreprise.



\## Scénario nominal



1\. Le collaborateur demande à déclarer un incident.

2\. Le système identifie le collaborateur auprès de l'annuaire (inclut le cas « S'authentifier »).

3\. Le système demande la catégorie du problème, sa description et l'étendue de l'impact (un poste, un service ou toute une agence).

4\. Le collaborateur fournit ces informations.

5\. Le système vérifie que les informations obligatoires sont présentes.

6\. Le système enregistre l'incident avec le collaborateur comme demandeur, la date de création et le statut « Nouveau ».

7\. Le système notifie le collaborateur de la création de son incident par la messagerie de l'entreprise.

8\. Le système place l'incident dans la file du support, qui en fixera la priorité.



\## Scénarios alternatifs



\- A1 (à l'étape 4) : le collaborateur joint un fichier, par exemple une capture d'écran. Le système vérifie le nombre, le format et la taille des fichiers. Si un fichier est refusé, le système l'écarte et en informe le collaborateur. Retour à l'étape 5.

\- A2 (à l'étape 1) : le collaborateur ne peut pas accéder au portail (réseau coupé) et contacte un technicien N1 par téléphone. Le technicien déclare l'incident en son nom ; le collaborateur reste le demandeur et le ticket indique qu'il provient d'un appel. Retour à l'étape 3.

\- A3 (à l'étape 5) : des informations obligatoires manquent. Le système demande au collaborateur de les compléter. Retour à l'étape 4.

\- A4 (à l'étape 6) : la catégorie est « Imprimante en panne ». Le système marque l'incident comme à transmettre au prestataire d'impression par le N1. Retour à l'étape 7.



\## Scénarios d'exception



\- E1 (à l'étape 2) : le compte du collaborateur n'existe pas dans l'annuaire (par exemple un stagiaire ou un prestataire). Le système refuse l'accès et indique de contacter la DSI par téléphone. Fin du cas.

\- E2 (à l'étape 2) : l'annuaire ne répond pas. Le système informe le collaborateur que l'identification est impossible pour le moment. Fin du cas.

\- E3 (à l'étape 6) : l'enregistrement de l'incident échoue. Aucun ticket n'est créé et le système invite le collaborateur à réessayer plus tard ou à contacter le support. Fin du cas.



\## Postconditions



\- Succès : un incident existe avec le statut « Nouveau », rattaché à son demandeur et daté ; il est dans la file du support ; le demandeur a été notifié.

\- Exception : aucun incident n'est créé.



\## Règles de gestion appliquées



\- RG-01

\- RG-02

\- RG-03

\- RG-04

\- RG-12

\- RG-13

\- RG-14

\- RG-15

