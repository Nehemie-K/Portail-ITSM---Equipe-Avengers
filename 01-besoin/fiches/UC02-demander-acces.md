\# UC02 - Demander l'accès à un logiciel



\- Acteur principal : Collaborateur

\- Acteurs secondaires : Manager, DSI, Annuaire Active Directory, Technicien N1, Technicien N2

\- Déclencheur : Un collaborateur a besoin d'un logiciel ou d'un accès à une application métier qu'il n'a pas.

\- Préconditions : Le collaborateur dispose d'un compte dans l'annuaire de l'entreprise.



\## Scénario nominal



1\. Le collaborateur demande à obtenir l'accès à un logiciel.

2\. Le système identifie le collaborateur auprès de l'annuaire (inclut le cas « S'authentifier »).

3\. Le système demande le service souhaité parmi ceux du catalogue et la justification du besoin.

4\. Le collaborateur fournit ces informations.

5\. Le système enregistre la demande avec le collaborateur comme demandeur, la date de création et le statut « En attente de validation ».

6\. Le système notifie le collaborateur de la création de sa demande par la messagerie de l'entreprise.

7\. Le système soumet la demande à la validation du manager du collaborateur.

8\. Le manager valide la demande.

9\. Le système transmet la demande validée au technicien chargé de son traitement (N1 pour un logiciel, N2 applications pour une application métier) et notifie le collaborateur.



\## Scénarios alternatifs



\- A1 (à l'étape 8) : le logiciel demandé est payant. Après la validation du manager, le système soumet aussi la demande à la validation du DSI. Le DSI valide. Retour à l'étape 9.

\- A2 (à l'étape 8) : le manager ne répond pas dans le délai prévu. Le système lui envoie un rappel et informe le DSI. La demande reste en attente jusqu'à la réponse du manager. Retour à l'étape 8.

\- A3 (à l'étape 4) : des informations obligatoires manquent. Le système demande au collaborateur de les compléter. Retour à l'étape 4.



\## Scénarios d'exception



\- E1 (à l'étape 2) : le compte du collaborateur n'existe pas dans l'annuaire. Le système refuse l'accès et indique de contacter la DSI. Fin du cas.

\- E2 (à l'étape 8) : le manager refuse la demande en indiquant un motif. Le système clôture la demande et notifie le collaborateur du refus et de son motif. Fin du cas.

\- E3 (à l'étape A1) : le DSI refuse la demande de logiciel payant en indiquant un motif. Le système clôture la demande et notifie le collaborateur et le manager du refus et de son motif. Fin du cas.



\## Postconditions



\- Succès : la demande est validée par toutes les personnes requises, transmise au technicien chargé de son traitement, et le demandeur est informé.

\- Exception : la demande est clôturée avec son motif de refus et le demandeur est informé ; aucun accès n'est accordé.



\## Règles de gestion appliquées



\- RG-01

\- RG-02

\- RG-03

\- RG-06

\- RG-07

\- RG-08

\- RG-13

