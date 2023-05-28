/*

   Partie A

*/


-- a1
-- Liste des personnes (nomPers-prenomPers) ayant déjà été inscrit au moins une fois à un événement ayant lieu sur un site dont le nom contient le mot « PARC ». Proposer plusieurs solutions possibles.
-- avec jointure
-- 11 lignes obtenues
SELECT DISTINCT p.nomPers, p.prenomPers
FROM PARTICIPANT p
INNER JOIN RESERVATION r ON p.cdPers = r.cdPers
INNER JOIN EVENEMENT e ON r.cdSite = e.cdSite AND r.numEv = e.numEv
INNER JOIN SITE s ON e.cdSite = s.cdSite
WHERE LOWER(s.nomSite) LIKE '%parc%';

-- avec sous-requête
SELECT DISTINCT p.nomPers, p.prenomPers
FROM PARTICIPANT p
WHERE p.cdPers IN (
    SELECT r.cdPers
    FROM RESERVATION r
    WHERE r.cdSite IN (
        SELECT s.cdSite
        FROM SITE s
        WHERE LOWER(s.nomSite) LIKE '%parc%'
    )
);

-- a2
-- Liste des sites (nomSite, typeSite, nomEv, nbPlaces, tarif) de type PCU ou PNA. 
-- Afficher le nombre de places disponibles pour chaque événement. Tri par type de site puis par nom.
-- On affichera aussi les sites sans événements.
-- Décoder le type de site (Afficher « Patrimoine Culturel » pour PCU et « Patrimoine Naturel » pour PNA). Remplacer les valeurs nulles par « --- ».
-- 29 lignes obtenues
SELECT s.nomSite, DECODE(s.tpSite, 'PCU', 'Patrimoine Culturel', 'PNA', 'Patrimoine Naturel', '---') AS typeSite, e.nomEv, e.nbPlaces, e.tarif
FROM SITE s
LEFT JOIN EVENEMENT e ON s.cdSite = e.cdSite
WHERE s.tpSite IN ('PCU', 'PNA')
ORDER BY s.tpSite, s.nomSite;

-- a3
-- Afficher le nombre de sites de type ASC pour chaque territoire.
-- 3 lignes obtenues
SELECT t.nomTerr, COUNT(s.cdSite) AS nbSites
FROM TERRITOIRE t
LEFT JOIN SITE s ON t.cdTerr = s.cdTerr
WHERE s.tpSite = 'ASC'
GROUP BY t.nomTerr;

-- a4
-- Liste des sites (nomSite, nomTerr) dont le thème « Parcs et jardins » avec les évènements programmées. 
-- Afficher aussi les sites pour lesquels on n’a enregistré aucune activité.
-- Tri par Territoire puis par site.
-- 17 lignes obtenues
SELECT s.nomSite, t.nomTerr, e.nomEv, e.dateDebEv, e.nbPlaces, e.tarif
FROM SITE s
LEFT JOIN TERRITOIRE t ON s.cdTerr = t.cdTerr
LEFT JOIN EVENEMENT e ON s.cdSite = e.cdSite
WHERE s.cdTheme = (
    SELECT cdTheme
    FROM THEME
    WHERE libThme = 'Parcs et jardins'
)
ORDER BY t.nomTerr, s.nomSite;


-- a5
-- Donner la liste des activités n’ayant été programmées dans aucun site. Donner toutes les versions possibles donnant ce résultat.
-- avec sous-requête
-- 2 lignes obtenues
SELECT a.nomAct
FROM ACTIVITE a
WHERE a.cdAct NOT IN (
    SELECT p.cdAct
    FROM PROGRAMME p
);

-- avec jointure
SELECT a.nomAct
FROM ACTIVITE a
LEFT JOIN PROGRAMME p ON a.cdAct = p.cdAct
WHERE p.cdAct IS NULL;

-- avec clause EXISTS
SELECT a.nomAct
FROM ACTIVITE a
WHERE NOT EXISTS (
    SELECT 1
    FROM PROGRAMME p
    WHERE a.cdAct = p.cdAct
);

-- avec MINUS
SELECT a.nomAct
FROM ACTIVITE a
MINUS
SELECT a.nomAct
FROM ACTIVITE a
INNER JOIN PROGRAMME p ON a.cdAct = p.cdAct;

-- a6
-- Afficher les personnes et le type de personne (tpPers) des participants de plus de 25 qui sont de type E (Etudiant).
-- Modifier leur type qui devient P (Particulier) au lieu de E
-- 1 ligne obtenue
SELECT p.nomPers, p.prenomPers, p.tpPers
FROM PARTICIPANT p
WHERE p.tpPers = 'E' AND EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM p.dateNais) > 25;

UPDATE PARTICIPANT p
SET p.tpPers = 'P'
WHERE p.tpPers = 'E' AND EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM p.dateNais) > 25;


-- a7
-- Afficher les événements sans reservation ayant un nb de places défini et devant avoir lieu avant le 20 juin 2023 dans la ville de « AVION ». 
-- Supprimer ces évènements.
-- 1 ligne obtenue
SELECT e.nomEv, e.dateDebEv, e.nbPlaces
FROM EVENEMENT e
WHERE e.nbPlaces IS NOT NULL AND e.dateDebEv < TO_DATE('20/06/2023', 'DD/MM/YYYY') 
AND e.cdSite IN (
    SELECT s.cdSite
    FROM SITE s
    WHERE s.villeSite = 'AVION'
)
AND (e.cdSite, e.numEv) NOT IN (
    SELECT r.cdSite, r.numEv
    FROM RESERVATION r
);

DELETE FROM EVENEMENT e
WHERE e.nbPlaces IS NOT NULL AND e.dateDebEv < TO_DATE('20/06/2023', 'DD/MM/YYYY')
AND e.cdSite IN (
    SELECT s.cdSite
    FROM SITE s
    WHERE s.villeSite = 'AVION'
)
AND (e.cdSite, e.numEv) NOT IN (
    SELECT r.cdSite, r.numEv
    FROM RESERVATION r
);

-- a8
-- Ajouter une réservation à la date du jour, de 15 places payées par CB pour le participant N°10 à l’événement « Concours de Pétanque » sur le site « Base de Loisirs ».
INSERT INTO RESERVATION
VALUES (10, 33, 1, SYSDATE, 15, 1);



/*

   Partie B

*/



-- b9
-- Ecrire une requête utilisant une fonction d’agrégat au choix (un seul groupe) et une sous-requête.
-- Afficher le nombre de participants par type de personne (tpPers) qui ont participé à au moins un événement.
-- 2 lignes obtenues
SELECT p.tpPers, COUNT(p.cdPers) AS nbParticipants
FROM PARTICIPANT p
WHERE p.cdPers IN (
    SELECT r.cdPers
    FROM RESERVATION r
)
GROUP BY p.tpPers;


-- b10
-- Ecrire une requête utilisant une fonction d’agrégat au choix (plusieurs groupes), l’opérateur BETWEEN et une jointure externe.
-- Afficher les sites (nomSite), leur theme (libThme) et le nombre d’événements (nbEv) qui ont eu lieu entre le 1er janvier 2023 et le 31 décembre 2023.
-- 16 lignes obtenues
SELECT s.nomSite, t.libThme, COUNT(e.numEv) AS nbEv
FROM SITE s
INNER JOIN THEME t ON s.cdTheme = t.cdTheme
LEFT JOIN EVENEMENT e ON s.cdSite = e.cdSite
WHERE e.dateDebEv BETWEEN TO_DATE('01/01/2023', 'DD/MM/YYYY') AND TO_DATE('31/12/2023', 'DD/MM/YYYY')
GROUP BY s.nomSite, t.libThme;


-- b11
-- Ecrire une requête utilisant une fonction d’agrégat sur plusieurs groupes et une sélection sur les groupes.
-- Afficher les sites (nomSite), le nombre d’événements (nbEv) et le nombre de participants (nbPers) pour les sites ayant eu au moins un événement.
-- 16 lignes obtenues
SELECT s.nomSite, COUNT(e.numEv) AS nbEv, COUNT(r.cdPers) AS nbPers
FROM SITE s
LEFT JOIN EVENEMENT e ON s.cdSite = e.cdSite
LEFT JOIN RESERVATION r ON e.cdSite = r.cdSite AND e.numEv = r.numEv
GROUP BY s.nomSite
HAVING COUNT(e.numEv) > 0;


-- b12
-- Ecrire une requête utilisant une fonction d’agrégat sur deux niveaux dans une sous requête.
-- Afficher les sites (nomSite), le nombre total de places (TotalPlaces) et le nombre de participants (NbParticipants) pour chaque site.
-- 16 lignes obtenues
SELECT s.cdSite, 
       s.nomSite, 
       SUM(e.nbPlaces) as TotalPlaces, 
       (SELECT COUNT(*) 
        FROM (SELECT DISTINCT r.cdPers 
              FROM RESERVATION r
              WHERE r.cdSite = s.cdSite)) as NbParticipants 
FROM SITE s
INNER JOIN EVENEMENT e ON s.cdSite = e.cdSite 
GROUP BY s.cdSite, s.nomSite 
ORDER BY TotalPlaces DESC;


-- b13
-- Afficher les sites (nomSite) et les événements (nomEv) qui n’ont pas de date de fin (dateFinEv) ou les participants (nomPers) qui n’ont pas d’adresse (adrPers).
-- 24 lignes obtenues
SELECT s.nomSite, e.nomEv
FROM SITE s, EVENEMENT e
WHERE s.cdSite = e.cdSite
AND e.dateFinEv IS NULL
UNION
SELECT s.nomSite, p.nomPers
FROM SITE s, PARTICIPANT p, RESERVATION r
WHERE s.cdSite = r.cdSite
AND p.cdPers = r.cdPers
AND p.adrPers IS NULL;


-- b14
-- Affiche les participants qui ont assisté à tous les événements du site "Ferme des aigrettes".
-- 49 lignes obtenues
SELECT p.nomPers, p.prenomPers
FROM PARTICIPANT p
WHERE NOT EXISTS (
    SELECT e.numEv
    FROM EVENEMENT e
    WHERE e.cdSite = '1' 
    AND NOT EXISTS (
        SELECT r.numEv
        FROM RESERVATION r
        WHERE r.cdPers = p.cdPers AND r.numEv = e.numEv AND r.cdSite = e.cdSite
    )
);



/*

   Partie C

c) Droits et privilèges
Mise en place des autorisations suivantes pour le compte ORACLE du second membre du binôme non encore utilisé :
• L’accès en écriture, modification et suppression de la table SITE
*/

GRANT INSERT, UPDATE, DELETE ON MARO0040.SITE TO LIEB0012;

-- L’accès suppression et en modification (uniquement pour les colonnes nbPlResa, dateResa et modeReglt) de la table RESERVATION.

GRANT UPDATE (nbPiResa, dateResa, modeReglt), DELETE ON RESERVATION TO LIEB0012;

-- L’accès en insertion et modification de la table EVENEMENT mais uniquement pour
-- le cdSite, le NumEv, le nomEv et la dateDebEv des événements ayant lieu en
-- JUILLET sur le territoire de la « côte d’Opale »

CREATE VIEW view_evenement
    AS (SELECT e.cdsite, e.numev, e.nomev, e.dateDebEv
    FROM EVENEMENT e
    INNER JOIN SITE s ON e.cdSite = s.cdSite
    INNER JOIN TERRITOIRE t ON s.cdTerr = t.cdTerr
    WHERE EXTRACT(MONTH FROM e.dateDebEv) = 7
        AND t.nomTerr = 'Côte d’opale');

GRANT INSERT, UPDATE ON EVENEMENT TO LIEB0012;


-- Grâce à la connexion sur le compte ORACLE du second membre de votre binôme :
-- Modifier la date de l’événement "Concours de Pétanque" qui a lieu sur le site "Base de Loisirs" qui est désormais fixé au 15/05/2023

UPDATE MARO0040.view_evenement
SET dateDebEv = TO_DATE('15/05/2023', 'DD/MM/YYYY')
WHERE LOWER(nomEv) = 'concours de pétanque'
AND cdSite = (SELECT cdSite FROM SITE WHERE LOWER(nomSite) = 'base de loisirs');


-- Supprimer les réservations dont la date est postérieure à la date de l’événement
-- concerné.

DELETE FROM MARO0040.RESERVATION 
WHERE TO_DATE('15/05/2023', 'DD-MM-YYYY') < dateResa;


