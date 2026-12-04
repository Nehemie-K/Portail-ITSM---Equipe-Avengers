\# Classes candidates du portail ITSM SLD



Test : si un nom a lui-même plusieurs informations, c'est une classe. Si c'est une simple valeur, c'est un attribut. Le système et ses acteurs externes sont rejetés.



\## Noms de la fiche UC01



\### Classes

\- Utilisateur : il a un nom, un e-mail et un rôle (UC01, étape 2, le système identifie le collaborateur).

\- Incident : c'est ce que le portail enregistre, avec plusieurs données (UC01, étape 6).

\- ServiceCatalogue : la catégorie a un libellé et un type (UC01, étape 3).

\- PieceJointe : un fichier a un nom, un format et une taille (UC01, scénario A1).



\### Attributs

\- description : un texte saisi par le demandeur (UC01, étape 3).

\- impact : un choix dans une liste fermée (UC01, étape 3).

\- statut : une valeur d'une liste fermée, « Nouveau » à la création (UC01, étape 6).

\- date de création : une simple date (UC01, étape 6).

\- origine : portail ou appel téléphonique (UC01, scénario A2).



\### Rejetés

\- annuaire : système externe, sans donnée à conserver.

\- messagerie : moyen de notifier, sans donnée à conserver (UC01, étape 7).

\- file du support : simple ensemble d'incidents (UC01, étape 8).

\- prestataire d'impression : acteur externe qui reçoit un e-mail (UC01, scénario A4).



\### Remarque

\- demandeur : ce n'est pas un attribut mais un lien entre Incident et Utilisateur (association, à dessiner à l'atelier 6).





\## Noms de la fiche UC02



\### Classes (nouvelles)

\- Demande : un ticket pour obtenir un accès, avec une justification (UC02, étape 1).

\- Validation : la décision d'une personne sur une demande, avec décision, motif et date (UC02, étapes 7 et 8, scénarios E2 et E3).



\### Classes déjà retenues

\- Utilisateur : le collaborateur, le manager, le DSI et le technicien chargé du traitement sont des rôles d'une même classe (UC02, étapes 1, 8 et 9).

\- ServiceCatalogue : le logiciel demandé est un service du catalogue (UC02, étape 3 et scénario A1).



\### Attributs (nouveaux)

\- justification : un texte de besoin, attribut de Demande (UC02, étape 3).

\- décision : valider ou refuser, liste fermée, attribut de Validation (UC02, étape 8).

\- motif : texte obligatoire en cas de refus, attribut de Validation (UC02, E2 et E3).

\- payant : vrai ou faux, attribut de ServiceCatalogue (UC02, scénario A1).

\- statut « En attente de validation » : nouvelle valeur de la liste du statut (UC02, étape 5).



\### Rejetés

\- annuaire, messagerie et notification : mêmes raisons que pour UC01.

\- rappel : action du portail, sans donnée à conserver (UC02, scénario A2).

\- délai prévu : valeur d'une règle de gestion, pas une donnée du ticket.



\### Liens à dessiner à l'atelier 6

\- manager : lien de Utilisateur vers Utilisateur (UC02, étape 7).

\- technicien chargé du traitement : lien entre le ticket et un Utilisateur, appelé « technicien affecté » (UC02, étape 9).





\## Verbes rattachés comme opérations



Règle : une opération va à la classe qui possède les données nécessaires.



\### Ticket

\- calculerPriorite() : déduit la priorité de l'impact et de l'urgence (RG-04, grille de priorités du DSI).

\- requalifierPriorite(priorite, motif) : le support corrige la priorité en donnant un motif (RG-04).

\- affecter(technicien) : le support affecte un technicien N1 (UC01, étape 8).

\- joindreFichier(fichier) : refuse au-delà de 3 pièces jointes (RG-12).

\- changerStatut(statut) : ajoute une ligne d'historique et déclenche la notification (RG-03, RG-13).

\- resoudre() : réservé aux techniciens (RG-10).

\- cloturer() : sur confirmation du demandeur ou automatiquement après 5 jours ouvrés (RG-10).

\- rouvrir() : possible pendant 10 jours (RG-11).

\- estEnRetard() : vrai si le ticket n'est pas pris en charge à temps (RG-05).



\### Incident

\- escalader(actionsRealisees) : le N1 transmet au N2 en renseignant les actions déjà réalisées (RG-09).



\### Demande

\- soumettreAValidation() : lance les validations exigées par le service du catalogue (UC02, étape 7, RG-06).



\### Validation

\- decider(decision, motif) : un refus exige un motif (RG-07).



\### Verbes non retenus

\- identifier, vérifier, enregistrer, notifier, placer : actions techniques du portail, sans donnée métier.

\- déclarer, demander : actions de l'utilisateur qui créent un ticket ; l'utilisateur ne possède pas les données du ticket.





\## Classe exigée par l'audit du DSI



\- HistoriqueStatut : une ligne par changement de statut, avec l'ancien statut, le nouveau statut, la date et l'auteur du changement. Source : courriel du DSI, « garder l'historique de chaque changement de statut d'un ticket (qui, quand, de quel statut à quel statut) » ; RG-03.



\## Liste finale des classes retenues (8)



1\. Utilisateur : nom, e-mail, rôle, manager (UC01, étape 2 ; UC02, étapes 1, 7 et 9).

2\. Ticket (classe abstraite) : numéro, description, impact, urgence, priorité, statut, date de création, origine (RG-02, RG-03).

3\. Incident : un ticket pour quelque chose qui ne fonctionne plus (UC01).

4\. Demande : un ticket pour obtenir un service ou un accès (UC02, étape 1).

5\. ServiceCatalogue : libellé, type, payant (UC01, étape 3 ; UC02, étape 3 ; RG-06).

6\. PieceJointe : nom de fichier, format, taille (UC01, scénario A1 ; RG-12).

7\. Validation : décision, motif, date de décision (UC02, étape 8 ; RG-07).

8\. HistoriqueStatut : ancien statut, nouveau statut, date, auteur (audit du DSI ; RG-03).



Énumérations pour l'atelier 6 : Statut (Nouveau, En attente de validation, En cours, Résolu, Clôturé), Priorité (P1 à P4), Impact (une personne, un service, une agence), Urgence (faible, moyenne, haute), Décision (validée, refusée).

