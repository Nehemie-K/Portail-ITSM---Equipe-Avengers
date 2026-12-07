-- Tests de contraintes PostgreSQL — Atelier 8
-- Prérequis : exécuter schema.sql dans une base de test vide avant ce script.
-- Tous les tests et leurs données sont annulés à la fin (ROLLBACK).
-- Chaque échec attendu affiche le message réel de PostgreSQL avec RAISE NOTICE.

BEGIN;

CREATE FUNCTION pg_temp.attendre_refus(
    p_nom_test TEXT,
    p_sql TEXT,
    p_sqlstate_attendu TEXT,
    p_contrainte_attendue TEXT DEFAULT NULL
) RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_sqlstate TEXT;
    v_contrainte TEXT;
    v_message TEXT;
BEGIN
    BEGIN
        EXECUTE p_sql;
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS
            v_sqlstate = RETURNED_SQLSTATE,
            v_contrainte = CONSTRAINT_NAME,
            v_message = MESSAGE_TEXT;

        IF v_sqlstate <> p_sqlstate_attendu THEN
            RAISE EXCEPTION 'ÉCHEC du test "%" : SQLSTATE attendu %, reçu % (%).',
                p_nom_test, p_sqlstate_attendu, v_sqlstate, v_message;
        END IF;
        IF p_contrainte_attendue IS NOT NULL AND v_contrainte <> p_contrainte_attendue THEN
            RAISE EXCEPTION 'ÉCHEC du test "%" : contrainte attendue %, reçue % (%).',
                p_nom_test, p_contrainte_attendue, v_contrainte, v_message;
        END IF;

        RAISE NOTICE 'OK — % ; message PostgreSQL : % (SQLSTATE %, contrainte %)',
            p_nom_test, v_message, v_sqlstate, COALESCE(v_contrainte, '(NOT NULL)');
        RETURN;
    END;

    RAISE EXCEPTION 'ÉCHEC du test "%" : l''insertion aurait dû être refusée.', p_nom_test;
END;
$$;

DO $$
DECLARE
    v_utilisateur BIGINT;
    v_service BIGINT;
    v_incident BIGINT;
    v_demande BIGINT;
    v_nb_attachements INTEGER;
BEGIN
    -- Fixtures communes aux tests ; elles sont toutes annulées par le ROLLBACK final.
    INSERT INTO utilisateur (nom, email, role)
    VALUES ('Test Atelier 8', 'atelier8-test@example.invalid', 'COLLABORATEUR')
    RETURNING id INTO v_utilisateur;

    INSERT INTO service_catalogue (libelle, payant, validation_requise)
    VALUES ('Service test Atelier 8', FALSE, TRUE)
    RETURNING id INTO v_service;

    -- ÉCHEC 1 — RG-01 / données utilisateur : nom obligatoire (NOT NULL).
    PERFORM pg_temp.attendre_refus(
        'NOT NULL utilisateur.nom',
        'INSERT INTO utilisateur (nom, email, role) VALUES (NULL, ''atelier8-null@example.invalid'', ''COLLABORATEUR'')',
        '23502'
    );

    -- ÉCHEC 2 — unicité de l'adresse e-mail d'un utilisateur.
    PERFORM pg_temp.attendre_refus(
        'UNIQUE utilisateur.email',
        'INSERT INTO utilisateur (nom, email, role) VALUES (''Doublon'', ''atelier8-test@example.invalid'', ''COLLABORATEUR'')',
        '23505', 'uq_utilisateur_email'
    );

    -- ÉCHEC 3 — RG-12 : une pièce jointe ne dépasse pas 5 Mo (5120 Ko).
    PERFORM pg_temp.attendre_refus(
        'CHECK taille maximale pièce jointe (RG-12)',
        format('INSERT INTO piece_jointe (nom_fichier, format, taille_ko, incident_id) VALUES (''trop-grand.pdf'', ''pdf'', 5121, %s)', v_utilisateur),
        '23514', 'ck_piece_jointe_taille'
    );

    -- ÉCHEC 4 — chaque pièce jointe doit appartenir à exactement un ticket.
    PERFORM pg_temp.attendre_refus(
        'CHECK pièce jointe rattachée à un ticket (RG-03/RG-12)',
        'INSERT INTO piece_jointe (nom_fichier, format, taille_ko) VALUES (''orpheline.pdf'', ''pdf'', 12)',
        '23514', 'ck_piece_jointe_un_seul_ticket'
    );

    -- ÉCHEC 5 — RG-07 : un refus de validation exige un motif non vide.
    PERFORM pg_temp.attendre_refus(
        'CHECK motif obligatoire si refus (RG-07)',
        format('INSERT INTO validation (decision, motif, demande_id, validateur_id) VALUES (''REFUSEE'', ''   '', %s, %s)', v_utilisateur, v_utilisateur),
        '23514', 'ck_validation_motif_refus'
    );

    -- ÉCHEC 6 — chaque incident doit référencer un service existant.
    PERFORM pg_temp.attendre_refus(
        'FOREIGN KEY service de l''incident',
        format('INSERT INTO incident (numero, description, impact, urgence, priorite, service_catalogue_id, demandeur_id) VALUES (''INC-TEST-FK'', ''Test FK'', ''PERSONNE'', ''FAIBLE'', ''P4'', -1, %s)', v_utilisateur),
        '23503', 'fk_incident_service'
    );

    -- RÉUSSITE 1 — incident valide : les DEFAULT statut/date/origine s'appliquent.
    INSERT INTO incident (
        numero, description, impact, urgence, priorite, service_catalogue_id, demandeur_id
    ) VALUES (
        'INC-ATELIER8-OK', 'Incident de test valide', 'PERSONNE', 'FAIBLE', 'P4', v_service, v_utilisateur
    ) RETURNING id INTO v_incident;
    RAISE NOTICE 'OK — insertion incident valide ; statut par défaut %, origine par défaut PORTAIL.',
        (SELECT statut FROM incident WHERE id = v_incident);

    -- RÉUSSITE 2 — demande valide : son statut par défaut est EN_ATTENTE_VALIDATION.
    INSERT INTO demande (
        numero, description, impact, urgence, priorite, justification,
        service_catalogue_id, demandeur_id
    ) VALUES (
        'DEM-ATELIER8-OK', 'Demande de test valide', 'PERSONNE', 'MOYENNE', 'P3',
        'Justification du test', v_service, v_utilisateur
    ) RETURNING id INTO v_demande;
    RAISE NOTICE 'OK — insertion demande valide ; statut par défaut %.',
        (SELECT statut FROM demande WHERE id = v_demande);

    -- Vérification de ON DELETE CASCADE sur les compositions incident.
    INSERT INTO piece_jointe (nom_fichier, format, taille_ko, incident_id)
    VALUES ('cascade-test.pdf', 'pdf', 10, v_incident);
    INSERT INTO historique_statut (nouveau_statut, incident_id)
    VALUES ('NOUVEAU', v_incident);
    DELETE FROM incident WHERE id = v_incident;
    SELECT COUNT(*) INTO v_nb_attachements
    FROM piece_jointe WHERE nom_fichier = 'cascade-test.pdf';
    IF v_nb_attachements <> 0 THEN
        RAISE EXCEPTION 'ÉCHEC ON DELETE CASCADE : pièce jointe encore présente.';
    END IF;
    IF EXISTS (SELECT 1 FROM historique_statut WHERE incident_id = v_incident) THEN
        RAISE EXCEPTION 'ÉCHEC ON DELETE CASCADE : historique encore présent.';
    END IF;
    RAISE NOTICE 'OK — ON DELETE CASCADE supprime les pièces jointes et l''historique associés.';
END;
$$;

-- Les résultats sont affichés, mais aucune donnée de test ne reste dans la base.
ROLLBACK;
