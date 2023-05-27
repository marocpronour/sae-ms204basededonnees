/*==============================================================*/
/* Nom de SGBD :  ORACLE Version 11g                            */
/* Date de création :  17/05/2023 23:56:47                      */
/*==============================================================*/


drop table EVENEMENT cascade constraints;

drop table PARTICIPANT cascade constraints;

drop table RESERVATION cascade constraints;

drop table SITE cascade constraints;

drop table TERRITOIRE cascade constraints;

drop table THEME cascade constraints;

drop table ACTIVITE cascade constraints;

drop table PROGRAMME cascade constraints;

drop sequence seq_participant;

/*==============================================================*/
/* Table : EVENEMENT                                            */
/*==============================================================*/
create table EVENEMENT 
(
   cdSite               INTEGER              not null,
   numEv                INTEGER              not null,
   nomEv                VARCHAR2(255)        not null,
   dateDebEv            DATE                 not null,
   dateFinEv            DATE                 null,
   nbPlaces             INTEGER              null
      constraint CKC_NBPLACES_EVENEMEN check (nbPlaces >= 20),
   tarif                NUMBER(10,2)         null
      constraint CKC_TARIF_EVENEMENT check (tarif >= 0),
   constraint PK_EVENEMENT primary key (cdSite, numEv)
);

/*==============================================================*/
/* Table : PARTICIPANT                                          */
/*==============================================================*/
create table PARTICIPANT 
(
   cdPers               INTEGER              not null,
   nomPers              VARCHAR2(255)        not null,
   prenomPers           VARCHAR2(255)        not null,
   adrPers              VARCHAR2(255)        null,
   cpPers               CHAR(5)              null,
   villePers            VARCHAR2(255)        null,
   telPers              VARCHAR2(255)        null,
   tpPers               CHAR(1)              not null
      constraint CKC_TPPERS_PARTICIP check (tpPers in ('P','C','E')),
   dateNais             DATE, -- Ajout de la colonne dateNais dans la table PARTICIPANT
   constraint PK_PARTICIPANT primary key (cdPers)
);

/*==============================================================*/
/* Table : RESERVATION                                          */
/*==============================================================*/
create table RESERVATION 
(
   cdPers               INTEGER              not null,
   cdSite               INTEGER              not null,
   numEv                INTEGER              not null,
   dateResa             DATE                 not null,
   nbPIResa             INTEGER              not null,
   modeReglt            VARCHAR2(255)        not null
      constraint CKC_MODEREGLT_RESERVAT check (modeReglt between '1' and '3'),
   constraint PK_RESERVATION primary key (cdSite, cdPers, numEv, dateResa)
);

/*==============================================================*/
/* Table : SITE                                                 */
/*==============================================================*/
create table SITE 
(
   cdSite               INTEGER              not null,
   cdTerr               INTEGER,
   cdTheme              INTEGER,
   nomSite              VARCHAR2(255)        not null,
   tpSite               VARCHAR2(255)        not null,
   adrSite              VARCHAR2(255)        null,
   cpSite               CHAR(5)              null,
   villeSite            VARCHAR2(255)        not null,
   emailSite            VARCHAR2(255),
   telSite              CHAR(14)             null,
   siteweb              VARCHAR2(255),
   constraint PK_SITE primary key (cdSite)
);

/*==============================================================*/
/* Table : TERRITOIRE                                           */
/*==============================================================*/
create table TERRITOIRE 
(
   cdTerr               INTEGER              not null,
   nomTerr              VARCHAR2(255)        not null,
   constraint PK_TERRITOIRE primary key (cdTerr)
);

/*==============================================================*/
/* Table : THEME                                                */
/*==============================================================*/
create table THEME 
(
   cdTheme              INTEGER              not null,
   libThme              VARCHAR2(255)        not null,
   constraint PK_THEME primary key (cdTheme)
);

alter table EVENEMENT
   add constraint FK_EVENEMEN_ASSOCIATI_SITE foreign key (cdSite)
      references SITE (cdSite);

ALTER TABLE EVENEMENT
  ADD (dureeEv AS (dateFinEv - dateDebEv));  -- Colonne virtuelle dureeEv (donnant la durée de l’événement en nombre de jours) dans la table EVENEMENT.


alter table RESERVATION
   add constraint FK_RESERVAT_ASSOCIATI_PARTICIP foreign key (cdPers)
      references PARTICIPANT (cdPers)
      ON DELETE CASCADE;

alter table RESERVATION
   add constraint FK_RESERVAT_ASSOCIATI_EVENEMEN foreign key (cdSite, numEv)
      references EVENEMENT (cdSite, numEv)
      ON DELETE CASCADE;

alter table SITE
   add constraint FK_SITE_ASSOCIATI_THEME foreign key (cdTheme)
      references THEME (cdTheme)
      ON DELETE SET NULL;

alter table SITE
   add constraint FK_SITE_ASSOCIATI_TERRITOI foreign key (cdTerr)
      references TERRITOIRE (cdTerr)
      ON DELETE SET NULL;

/*==============================================================*/
/* Table : ACTIVITE                                             */
/*==============================================================*/
create table ACTIVITE 
(
   cdAct                CHAR(1)              not null,
   nomAct               VARCHAR2(255)        not null,
   constraint PK_ACTIVITE primary key (cdAct)
);

/*==============================================================*/
/* Table : PROGRAMME                                            */
/*==============================================================*/
create table PROGRAMME 
(
   cdAct                CHAR(1)              not null,
   cdSite               INTEGER              not null,
   tpPublic             VARCHAR2(255)        not null
      constraint CKC_TPPUBLIC_PROGRAMM check (tpPublic in ('TOUS', '+18', '+10', '+5')),
   constraint PK_PROGRAMME primary key (cdAct, cdSite)
);

alter table PROGRAMME
   add constraint FK_PROGRAMME_ASSOCIATI_ACTIVITE foreign key (cdAct)
      references ACTIVITE (cdAct)
      ON DELETE CASCADE;
      
alter table PROGRAMME
   add constraint FK_PROGRAMME_ASSOCIATI_SITE foreign key (cdSite)
      references SITE (cdSite)
      ON DELETE CASCADE;

/* Récupération des données de la table TESTSAELD.ACTIVITE dans la table ACTIVITE : */
INSERT INTO ACTIVITE 
SELECT CDACT, LIBACT 
FROM TESTSAELD.ACTIVITE;

/* Insertions de données dans la table THEME : */
INSERT ALL
   INTO THEME (cdTheme, libThme) VALUES (1, 'Animaux')
   INTO THEME (cdTheme, libThme) VALUES (2, 'Sport')
   INTO THEME (cdTheme, libThme) VALUES (3, 'Bateaux')
   INTO THEME (cdTheme, libThme) VALUES (4, 'Ferme pédagogique')
   INTO THEME (cdTheme, libThme) VALUES (5, 'Parcs et jardins')
   INTO THEME (cdTheme, libThme) VALUES (6, 'Jeux pour enfants')
   INTO THEME (cdTheme, libThme) VALUES (7, 'Patrimoine')
   INTO THEME (cdTheme, libThme) VALUES (8, 'Parcours Sportifs')
   INTO THEME (cdTheme, libThme) VALUES (9, 'Golf')
   INTO THEME (cdTheme, libThme) VALUES (10, 'Sports nautiques')
   INTO THEME (cdTheme, libThme) VALUES (11, 'Parc d’attractions')
SELECT * FROM dual;

/* Insertions de données dans la table TERRITOIRE : */
INSERT ALL
   INTO TERRITOIRE (cdTerr, nomTerr) VALUES (1, 'Autour du Louvres - Lens')
   INTO TERRITOIRE (cdTerr, nomTerr) VALUES (2, 'Vallées et Marais')
   INTO TERRITOIRE (cdTerr, nomTerr) VALUES (3, 'Côte d’opale')
SELECT * FROM dual;


/* Insertions de données dans la table PARTICIPANT
Création d'une séquence : */
CREATE SEQUENCE seq_participant
 START WITH     1
 INCREMENT BY   1;


/*Insertion des données à partir de la table EMPRUNTEUR : */
INSERT INTO PARTICIPANT
SELECT seq_participant.NEXTVAL, e.nomPers, e.prenomPers, e.adrPers, e.cpPers, e.villePers, e.telPers, e.tpPers, e.dateNais 
FROM TESTS1.EMPRUNTEUR e;

/* Insertion des données à partir de la table CLIENT : */
INSERT INTO PARTICIPANT
SELECT seq_participant.NEXTVAL, c.nom, c.prnm, c.adr, c.CP, c.localite, NULL, 'P', c.datNs
FROM TESTS1.CLIENT c;


/* Insertion des données de la table TESTSAELD.SITE dans la table SITE : */
INSERT INTO SITE
SELECT ts.cdSite, ts.cdTerr, ts.cdTheme, ts.nomSite, ts.tpSite, ts.adrSite, ts.cpSite, ts.villeSite, ts.emailSite, ts.telSite, ts.siteWeb
FROM TESTSAELD.SITE ts
LEFT JOIN TERRITOIRE t ON ts.cdTerr = t.cdTerr
LEFT JOIN THEME th ON ts.cdTheme = th.cdTheme
WHERE 
    (ts.cdTerr IS NULL OR t.cdTerr IS NOT NULL) AND
    (ts.cdTheme IS NULL OR th.cdTheme IS NOT NULL);

/* Insertion des données de la table TESTSAELD.EVENEMENT dans la table EVENEMENT : */
INSERT INTO EVENEMENT (cdSite, numEv, nomEv, dateDebEv, dateFinEv, nbPlaces, tarif)
SELECT te.cdSite, te.numEv, te.nomEv, te.dateDebEv, te.dateFinEv, te.nbPlaces, te.tarif
FROM TESTSAELD.EVENEMENT te
INNER JOIN SITE s ON te.cdSite = s.cdSite
WHERE (te.nbPlaces >= 20 OR te.nbPlaces IS NULL) AND (te.tarif >= 0 OR te.tarif IS NULL);

/* Insertion des données de la table TESTSAELD.INSCRIPTION dans la table RESERVATION : */
INSERT INTO RESERVATION (cdPers, cdSite, numEv, dateResa, nbPIResa, modeReglt)
SELECT ti.cdPers, ti.cdSite, ti.numEv, ti.dateInscr, ti.nbPlResa, TO_CHAR(ti.modeReglt)
FROM TESTSAELD.INSCRIPTION ti
INNER JOIN PARTICIPANT p ON ti.cdPers = p.cdPers
INNER JOIN EVENEMENT e ON ti.cdSite = e.cdSite AND ti.numEv = e.numEv
WHERE ti.modeReglt BETWEEN 1 AND 3;

/* Indexes sur les clés étrangères : */
CREATE INDEX idx_evenement_cdsite ON EVENEMENT(cdSite);
CREATE INDEX idx_reservation_cdpers ON RESERVATION(cdPers);
CREATE INDEX idx_reservation_cdsite_numEv ON RESERVATION(cdSite, numEv);
CREATE INDEX idx_site_cdTheme ON SITE(cdTheme);
CREATE INDEX idx_site_cdTerr ON SITE(cdTerr);
CREATE INDEX idx_programme_cdAct ON PROGRAMME(cdAct);
CREATE INDEX idx_programme_cdSite ON PROGRAMME(cdSite);

/* Index sur le nom des sites : */
CREATE INDEX idx_site_nomSite ON SITE(nomSite);

/* Index sur les noms-prénoms des participants : */
CREATE INDEX idx_participant_nomPers_prenomPers ON PARTICIPANT(nomPers, prenomPers);

/* Index sur les noms des activités : */
CREATE INDEX idx_activite_nomAct ON ACTIVITE(nomAct);

