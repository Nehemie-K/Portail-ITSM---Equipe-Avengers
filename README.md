\# Portail ITSM SLD - Équipe Avengers



\## Membres et rôles de la séance 1

\- Nehemie Kouakou : Chef de projet

\- Kouadio Jaures : Analyste métier

\- Tiemele Yoan : Architecte

\- Diallo Zoumana : Responsable du dépôt

\- Vondoli Koffi Abraham : Architecte



\## Hypothèses

\- \[HYPOTHÈSE] Les stagiaires et prestataires sans compte dans l'annuaire sont hors périmètre de la version 1 : le portail n'accepte que les comptes Windows de l'annuaire.

\- \[HYPOTHÈSE] Alerte au responsable du support si un ticket n'est pas pris en charge 2 heures ouvrées après sa création.

\- \[HYPOTHÈSE] Sans réponse du manager après 3 jours ouvrés : rappel au manager et information du DSI, sans approbation automatique.

\- \[HYPOTHÈSE] Clôture automatique d'un ticket résolu après 5 jours ouvrés sans réponse du demandeur ; réouverture possible pendant 10 jours.

\- \[HYPOTHÈSE] Pièces jointes : 3 fichiers maximum, 5 Mo chacun, images et PDF uniquement.



\## Diagramme d'activité : traiter un incident



!\[Diagramme d'activité](01-besoin/activite-traiter-incident.png)



Ce diagramme (`01-besoin/activite-traiter-incident.puml`, écrit en PlantUML) décrit le parcours d'un incident, de sa déclaration à sa clôture. Chaque colonne, appelée couloir, correspond à un acteur et indique qui réalise l'action.



\### Les 5 couloirs



\- \*\*Collaborateur\*\* : déclare l'incident, complète les informations, confirme la résolution ou rouvre l'incident.

\- \*\*Portail\*\* : vérifie, enregistre, notifie, alerte, passe à l'état Résolu, clôture et conserve l'historique.

\- \*\*Responsable du support\*\* : fixe la priorité, affecte à un technicien N1 et relance en cas de retard.

\- \*\*Technicien N1\*\* : prend en charge, diagnostique, puis résout ou escalade.

\- \*\*Technicien N2\*\* : résout les incidents escaladés.



\### Le déroulement



1\. Le Collaborateur déclare l'incident.

2\. Le Portail vérifie les informations obligatoires. Si elles manquent, le Collaborateur les complète.

3\. Le Portail enregistre l'incident, puis, en parallèle, notifie le demandeur et place l'incident dans la file du support.

4\. Le Responsable du support fixe la priorité et affecte l'incident à un technicien N1.

5\. Si l'incident n'est pas pris en charge dans les 2 heures ouvrées, le Portail alerte le Responsable du support, qui relance la prise en charge.

6\. Le Technicien N1 prend l'incident en charge et le diagnostique.

7\. Si le N1 peut le résoudre, il le fait. Sinon, il consigne les actions déjà réalisées et le Technicien N2 résout l'incident escaladé.

8\. Le Portail passe l'incident à l'état Résolu et notifie le demandeur.

9\. Sans réponse du demandeur sous 5 jours ouvrés, le Portail clôture automatiquement. Sinon, le demandeur confirme la résolution ou rouvre l'incident.

10\. Si l'incident est rouvert, le traitement reprend. Sinon, le Portail conserve l'historique complet et le processus se termine.



\### Les situations demandées



\- \*\*Escalade vers le N2\*\* : décision « Résolution possible par le N1 ? ».

\- \*\*Alerte de délai dépassé\*\* : décision « Incident pris en charge dans les 2 heures ouvrées ? ».

\- \*\*Réouverture par le demandeur\*\* : le Collaborateur rouvre l'incident, et la boucle renvoie au traitement.

\- \*\*Clôture automatique\*\* : le Portail clôture sans réponse du demandeur après 5 jours ouvrés.



\### Lien avec les règles de gestion



\- Informations complètes ? : scénario alternatif A3 de la fiche UC01.

\- Prise en charge sous 2 heures ouvrées ? : RG-05.

\- Résolution possible par le N1 ? : RG-09.

\- Réponse du demandeur sous 5 jours ouvrés ? : RG-10.

\- Résolution confirmée ? : RG-10 et RG-11.

\- Incident rouvert par le demandeur ? : RG-11.



Les durées de 2 heures, 5 jours et 10 jours sont des hypothèses (voir la section Hypothèses plus haut), car elles ne figurent pas dans le dossier du client.

